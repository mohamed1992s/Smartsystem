using Microsoft.EntityFrameworkCore;
using SPFS.Application.Common.Exceptions;
using SPFS.Application.DTOs.CriticalCare;
using SPFS.Application.Interfaces;
using SPFS.Domain.Entities;
using SPFS.Domain.Enums;
using SPFS.Infrastructure.Persistence;

namespace SPFS.Infrastructure.Services;

public class CriticalCareService : ICriticalCareService
{
    private readonly AppDbContext _db;

    public CriticalCareService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<IReadOnlyList<IcuRoomDto>> GetIcuRoomsAsync(CancellationToken ct = default)
    {
        var rooms = await IcuRoomQuery()
            .OrderBy(r => r.Floor)
            .ThenBy(r => r.RoomNumber)
            .ToListAsync(ct);

        return rooms.Select(MapIcuRoom).ToList();
    }

    public async Task<IReadOnlyList<IcuRoomDto>> GetAvailableIcuRoomsAsync(CancellationToken ct = default)
    {
        var rooms = await IcuRoomQuery()
            .Where(r => r.Status == CriticalCareResourceStatus.Available)
            .OrderBy(r => r.Floor)
            .ThenBy(r => r.RoomNumber)
            .ToListAsync(ct);

        return rooms.Select(MapIcuRoom).ToList();
    }

    public async Task<IcuRoomDto> GetIcuRoomAsync(int id, CancellationToken ct = default)
    {
        var room = await IcuRoomQuery()
            .FirstOrDefaultAsync(r => r.Id == id, ct)
            ?? throw new NotFoundException("ICU room not found.");

        return MapIcuRoom(room);
    }

    public async Task<IcuRoomDto> CreateIcuRoomAsync(CreateIcuRoomRequest request, CancellationToken ct = default)
    {
        var room = new IcuRoom
        {
            RoomNumber = CleanRequired(request.RoomNumber, "Room number", 50),
            Floor = request.Floor,
            BedNumber = CleanOptional(request.BedNumber, 50),
            IcuType = request.IcuType,
            Status = CriticalCareResourceStatus.Available,
            HasVentilator = request.HasVentilator,
            HasMonitor = request.HasMonitor,
            HasOxygen = request.HasOxygen,
            Notes = CleanOptional(request.Notes, 2000),
            PricePerDay = request.PricePerDay,
            LastCleanedAt = request.LastCleanedAt,
            CreatedAt = DateTime.UtcNow
        };

        _db.IcuRooms.Add(room);
        await _db.SaveChangesAsync(ct);
        return await GetIcuRoomAsync(room.Id, ct);
    }

    public async Task<IcuRoomDto> UpdateIcuRoomAsync(int id, UpdateIcuRoomRequest request, CancellationToken ct = default)
    {
        var room = await _db.IcuRooms.FirstOrDefaultAsync(r => r.Id == id, ct)
            ?? throw new NotFoundException("ICU room not found.");

        room.RoomNumber = CleanRequired(request.RoomNumber, "Room number", 50);
        room.Floor = request.Floor;
        room.BedNumber = CleanOptional(request.BedNumber, 50);
        room.IcuType = request.IcuType;
        room.Status = request.Status;
        room.HasVentilator = request.HasVentilator;
        room.HasMonitor = request.HasMonitor;
        room.HasOxygen = request.HasOxygen;
        room.Notes = CleanOptional(request.Notes, 2000);
        room.PricePerDay = request.PricePerDay;
        room.LastCleanedAt = request.LastCleanedAt;
        room.UpdatedAt = DateTime.UtcNow;
        if (request.Status is CriticalCareResourceStatus.Available or CriticalCareResourceStatus.Maintenance)
            room.CurrentPatientId = null;

        await _db.SaveChangesAsync(ct);
        return await GetIcuRoomAsync(room.Id, ct);
    }

    public async Task<IcuRoomDto> UpdateIcuRoomStatusAsync(
        int id,
        CriticalCareResourceStatus status,
        CancellationToken ct = default)
    {
        var room = await _db.IcuRooms.FirstOrDefaultAsync(r => r.Id == id, ct)
            ?? throw new NotFoundException("ICU room not found.");

        room.Status = status;
        room.UpdatedAt = DateTime.UtcNow;
        if (status is CriticalCareResourceStatus.Available or CriticalCareResourceStatus.Maintenance)
            room.CurrentPatientId = null;

        await _db.SaveChangesAsync(ct);
        return await GetIcuRoomAsync(room.Id, ct);
    }

    public async Task<IcuBookingDto> CreateIcuBookingAsync(
        CreateIcuBookingRequest request,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var room = await _db.IcuRooms.FirstOrDefaultAsync(r => r.Id == request.IcuRoomId, ct)
            ?? throw new NotFoundException("ICU room not found.");
        EnsureBookable(room.Status, "ICU room");

        var patient = await ResolvePatientAsync(request.PatientId, callerUserId, isAdmin, isDoctor, isPatient, ct);
        var doctorId = await ResolveDoctorIdAsync(callerUserId, isDoctor, patient, ct);
        ValidateDates(request.StartDate, request.EndDate);

        var booking = new IcuBooking
        {
            IcuRoomId = room.Id,
            PatientId = patient.PatientId,
            DoctorId = doctorId,
            RequestedByUserId = callerUserId,
            StartDate = request.StartDate,
            EndDate = request.EndDate,
            Reason = CleanRequired(request.Reason, "Reason", 1000),
            Urgency = request.Urgency,
            Status = CriticalCareBookingStatus.Pending,
            CreatedAt = DateTime.UtcNow
        };

        _db.IcuBookings.Add(booking);
        await _db.SaveChangesAsync(ct);
        return await LoadIcuBookingDtoAsync(booking.Id, ct);
    }

    public async Task<IReadOnlyList<IcuBookingDto>> GetMyIcuBookingsAsync(
        string callerUserId,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var query = IcuBookingQuery();
        if (isPatient)
        {
            var patient = await GetPatientByUserIdAsync(callerUserId, ct);
            query = query.Where(b => b.PatientId == patient.PatientId);
        }
        else if (isDoctor)
        {
            var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
            query = query.Where(b => b.DoctorId == doctor.DoctorId || b.Patient.DoctorId == doctor.DoctorId);
        }
        else
        {
            return Array.Empty<IcuBookingDto>();
        }

        var bookings = await query.OrderByDescending(b => b.CreatedAt).ToListAsync(ct);
        return bookings.Select(MapIcuBooking).ToList();
    }

    public async Task<IReadOnlyList<IcuBookingDto>> GetAllIcuBookingsAsync(CancellationToken ct = default)
    {
        var bookings = await IcuBookingQuery()
            .OrderByDescending(b => b.CreatedAt)
            .Take(500)
            .ToListAsync(ct);

        return bookings.Select(MapIcuBooking).ToList();
    }

    public async Task<IcuBookingDto> GetIcuBookingAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var booking = await IcuBookingQuery().FirstOrDefaultAsync(b => b.Id == id, ct)
            ?? throw new NotFoundException("ICU booking not found.");

        await EnsureCanViewIcuBookingAsync(booking, callerUserId, isAdmin, isDoctor, isPatient, ct);
        return MapIcuBooking(booking);
    }

    public async Task<IcuBookingDto> UpdateIcuBookingStatusAsync(
        int id,
        UpdateIcuBookingStatusRequest request,
        CancellationToken ct = default)
    {
        var booking = await _db.IcuBookings
            .Include(b => b.IcuRoom)
            .FirstOrDefaultAsync(b => b.Id == id, ct)
            ?? throw new NotFoundException("ICU booking not found.");

        if (request.Status == CriticalCareBookingStatus.Rejected &&
            string.IsNullOrWhiteSpace(request.RejectionReason))
        {
            throw new AppException("Rejection reason is required.");
        }

        ApplyIcuBookingStatus(booking, request.Status, request.RejectionReason);
        await _db.SaveChangesAsync(ct);
        return await LoadIcuBookingDtoAsync(booking.Id, ct);
    }

    public async Task<IcuBookingDto> CancelIcuBookingAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var booking = await _db.IcuBookings
            .Include(b => b.IcuRoom)
            .Include(b => b.Patient)
            .FirstOrDefaultAsync(b => b.Id == id, ct)
            ?? throw new NotFoundException("ICU booking not found.");

        await EnsureCanViewIcuBookingAsync(booking, callerUserId, isAdmin, isDoctor, isPatient, ct);
        ApplyIcuBookingStatus(booking, CriticalCareBookingStatus.Cancelled, null);
        await _db.SaveChangesAsync(ct);
        return await LoadIcuBookingDtoAsync(booking.Id, ct);
    }

    public async Task<IReadOnlyList<NeonatalIncubatorDto>> GetIncubatorsAsync(CancellationToken ct = default)
    {
        var incubators = await IncubatorQuery()
            .OrderBy(i => i.Floor)
            .ThenBy(i => i.RoomNumber)
            .ThenBy(i => i.IncubatorNumber)
            .ToListAsync(ct);

        return incubators.Select(MapIncubator).ToList();
    }

    public async Task<IReadOnlyList<NeonatalIncubatorDto>> GetAvailableIncubatorsAsync(CancellationToken ct = default)
    {
        var incubators = await IncubatorQuery()
            .Where(i => i.Status == CriticalCareResourceStatus.Available)
            .OrderBy(i => i.Floor)
            .ThenBy(i => i.RoomNumber)
            .ThenBy(i => i.IncubatorNumber)
            .ToListAsync(ct);

        return incubators.Select(MapIncubator).ToList();
    }

    public async Task<NeonatalIncubatorDto> GetIncubatorAsync(int id, CancellationToken ct = default)
    {
        var incubator = await IncubatorQuery()
            .FirstOrDefaultAsync(i => i.Id == id, ct)
            ?? throw new NotFoundException("Incubator not found.");

        return MapIncubator(incubator);
    }

    public async Task<NeonatalIncubatorDto> CreateIncubatorAsync(
        CreateIncubatorRequest request,
        CancellationToken ct = default)
    {
        var incubator = new NeonatalIncubator
        {
            IncubatorNumber = CleanRequired(request.IncubatorNumber, "Incubator number", 50),
            RoomNumber = CleanRequired(request.RoomNumber, "Room number", 50),
            Floor = request.Floor,
            IncubatorType = request.IncubatorType,
            Status = CriticalCareResourceStatus.Available,
            HasOxygenSupport = request.HasOxygenSupport,
            HasPhototherapy = request.HasPhototherapy,
            HasVentilatorSupport = request.HasVentilatorSupport,
            WeightRange = CleanOptional(request.WeightRange, 100),
            Notes = CleanOptional(request.Notes, 2000),
            PricePerDay = request.PricePerDay,
            LastCleanedAt = request.LastCleanedAt,
            CreatedAt = DateTime.UtcNow
        };

        _db.NeonatalIncubators.Add(incubator);
        await _db.SaveChangesAsync(ct);
        return await GetIncubatorAsync(incubator.Id, ct);
    }

    public async Task<NeonatalIncubatorDto> UpdateIncubatorAsync(
        int id,
        UpdateIncubatorRequest request,
        CancellationToken ct = default)
    {
        var incubator = await _db.NeonatalIncubators.FirstOrDefaultAsync(i => i.Id == id, ct)
            ?? throw new NotFoundException("Incubator not found.");

        incubator.IncubatorNumber = CleanRequired(request.IncubatorNumber, "Incubator number", 50);
        incubator.RoomNumber = CleanRequired(request.RoomNumber, "Room number", 50);
        incubator.Floor = request.Floor;
        incubator.IncubatorType = request.IncubatorType;
        incubator.Status = request.Status;
        incubator.HasOxygenSupport = request.HasOxygenSupport;
        incubator.HasPhototherapy = request.HasPhototherapy;
        incubator.HasVentilatorSupport = request.HasVentilatorSupport;
        incubator.WeightRange = CleanOptional(request.WeightRange, 100);
        incubator.Notes = CleanOptional(request.Notes, 2000);
        incubator.PricePerDay = request.PricePerDay;
        incubator.LastCleanedAt = request.LastCleanedAt;
        incubator.UpdatedAt = DateTime.UtcNow;
        if (request.Status is CriticalCareResourceStatus.Available or CriticalCareResourceStatus.Maintenance)
            incubator.CurrentPatientId = null;

        await _db.SaveChangesAsync(ct);
        return await GetIncubatorAsync(incubator.Id, ct);
    }

    public async Task<NeonatalIncubatorDto> UpdateIncubatorStatusAsync(
        int id,
        CriticalCareResourceStatus status,
        CancellationToken ct = default)
    {
        var incubator = await _db.NeonatalIncubators.FirstOrDefaultAsync(i => i.Id == id, ct)
            ?? throw new NotFoundException("Incubator not found.");

        incubator.Status = status;
        incubator.UpdatedAt = DateTime.UtcNow;
        if (status is CriticalCareResourceStatus.Available or CriticalCareResourceStatus.Maintenance)
            incubator.CurrentPatientId = null;

        await _db.SaveChangesAsync(ct);
        return await GetIncubatorAsync(incubator.Id, ct);
    }

    public async Task<IncubatorBookingDto> CreateIncubatorBookingAsync(
        CreateIncubatorBookingRequest request,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var incubator = await _db.NeonatalIncubators.FirstOrDefaultAsync(i => i.Id == request.IncubatorId, ct)
            ?? throw new NotFoundException("Incubator not found.");
        EnsureBookable(incubator.Status, "Incubator");

        var patient = await ResolvePatientAsync(request.PatientId, callerUserId, isAdmin, isDoctor, isPatient, ct);
        var doctorId = await ResolveDoctorIdAsync(callerUserId, isDoctor, patient, ct);
        ValidateDates(request.StartDate, request.EndDate);

        var booking = new IncubatorBooking
        {
            IncubatorId = incubator.Id,
            PatientId = patient.PatientId,
            DoctorId = doctorId,
            RequestedByUserId = callerUserId,
            BabyName = CleanOptional(request.BabyName, 200),
            BabyAgeDays = request.BabyAgeDays,
            BabyWeight = request.BabyWeight,
            StartDate = request.StartDate,
            EndDate = request.EndDate,
            Reason = CleanRequired(request.Reason, "Reason", 1000),
            Urgency = request.Urgency,
            Status = CriticalCareBookingStatus.Pending,
            CreatedAt = DateTime.UtcNow
        };

        _db.IncubatorBookings.Add(booking);
        await _db.SaveChangesAsync(ct);
        return await LoadIncubatorBookingDtoAsync(booking.Id, ct);
    }

    public async Task<IReadOnlyList<IncubatorBookingDto>> GetMyIncubatorBookingsAsync(
        string callerUserId,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var query = IncubatorBookingQuery();
        if (isPatient)
        {
            var patient = await GetPatientByUserIdAsync(callerUserId, ct);
            query = query.Where(b => b.PatientId == patient.PatientId);
        }
        else if (isDoctor)
        {
            var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
            query = query.Where(b => b.DoctorId == doctor.DoctorId || b.Patient.DoctorId == doctor.DoctorId);
        }
        else
        {
            return Array.Empty<IncubatorBookingDto>();
        }

        var bookings = await query.OrderByDescending(b => b.CreatedAt).ToListAsync(ct);
        return bookings.Select(MapIncubatorBooking).ToList();
    }

    public async Task<IReadOnlyList<IncubatorBookingDto>> GetAllIncubatorBookingsAsync(CancellationToken ct = default)
    {
        var bookings = await IncubatorBookingQuery()
            .OrderByDescending(b => b.CreatedAt)
            .Take(500)
            .ToListAsync(ct);

        return bookings.Select(MapIncubatorBooking).ToList();
    }

    public async Task<IncubatorBookingDto> GetIncubatorBookingAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var booking = await IncubatorBookingQuery().FirstOrDefaultAsync(b => b.Id == id, ct)
            ?? throw new NotFoundException("Incubator booking not found.");

        await EnsureCanViewIncubatorBookingAsync(booking, callerUserId, isAdmin, isDoctor, isPatient, ct);
        return MapIncubatorBooking(booking);
    }

    public async Task<IncubatorBookingDto> UpdateIncubatorBookingStatusAsync(
        int id,
        UpdateIncubatorBookingStatusRequest request,
        CancellationToken ct = default)
    {
        var booking = await _db.IncubatorBookings
            .Include(b => b.Incubator)
            .FirstOrDefaultAsync(b => b.Id == id, ct)
            ?? throw new NotFoundException("Incubator booking not found.");

        if (request.Status == CriticalCareBookingStatus.Rejected &&
            string.IsNullOrWhiteSpace(request.RejectionReason))
        {
            throw new AppException("Rejection reason is required.");
        }

        ApplyIncubatorBookingStatus(booking, request.Status, request.RejectionReason);
        await _db.SaveChangesAsync(ct);
        return await LoadIncubatorBookingDtoAsync(booking.Id, ct);
    }

    public async Task<IncubatorBookingDto> CancelIncubatorBookingAsync(
        int id,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct = default)
    {
        var booking = await _db.IncubatorBookings
            .Include(b => b.Incubator)
            .Include(b => b.Patient)
            .FirstOrDefaultAsync(b => b.Id == id, ct)
            ?? throw new NotFoundException("Incubator booking not found.");

        await EnsureCanViewIncubatorBookingAsync(booking, callerUserId, isAdmin, isDoctor, isPatient, ct);
        ApplyIncubatorBookingStatus(booking, CriticalCareBookingStatus.Cancelled, null);
        await _db.SaveChangesAsync(ct);
        return await LoadIncubatorBookingDtoAsync(booking.Id, ct);
    }

    private IQueryable<IcuRoom> IcuRoomQuery() =>
        _db.IcuRooms.AsNoTracking().Include(r => r.CurrentPatient).ThenInclude(p => p.User);

    private IQueryable<IcuBooking> IcuBookingQuery() =>
        _db.IcuBookings.AsNoTracking()
            .Include(b => b.IcuRoom)
            .Include(b => b.Patient).ThenInclude(p => p.User)
            .Include(b => b.Doctor).ThenInclude(d => d.User);

    private IQueryable<NeonatalIncubator> IncubatorQuery() =>
        _db.NeonatalIncubators.AsNoTracking().Include(i => i.CurrentPatient).ThenInclude(p => p.User);

    private IQueryable<IncubatorBooking> IncubatorBookingQuery() =>
        _db.IncubatorBookings.AsNoTracking()
            .Include(b => b.Incubator)
            .Include(b => b.Patient).ThenInclude(p => p.User)
            .Include(b => b.Doctor).ThenInclude(d => d.User);

    private async Task<IcuBookingDto> LoadIcuBookingDtoAsync(int id, CancellationToken ct)
    {
        var booking = await IcuBookingQuery().FirstAsync(b => b.Id == id, ct);
        return MapIcuBooking(booking);
    }

    private async Task<IncubatorBookingDto> LoadIncubatorBookingDtoAsync(int id, CancellationToken ct)
    {
        var booking = await IncubatorBookingQuery().FirstAsync(b => b.Id == id, ct);
        return MapIncubatorBooking(booking);
    }

    private static void EnsureBookable(CriticalCareResourceStatus status, string resourceName)
    {
        if (status is CriticalCareResourceStatus.Occupied or CriticalCareResourceStatus.Maintenance)
            throw new AppException($"{resourceName} is not available for booking.");
    }

    private static void ValidateDates(DateTime startDate, DateTime? endDate)
    {
        if (endDate.HasValue && endDate.Value < startDate)
            throw new AppException("End date cannot be before start date.");
    }

    private void ApplyIcuBookingStatus(
        IcuBooking booking,
        CriticalCareBookingStatus status,
        string? rejectionReason)
    {
        if (booking.Status == CriticalCareBookingStatus.Completed && status != CriticalCareBookingStatus.Completed)
            throw new AppException("Completed bookings cannot be changed.");

        var now = DateTime.UtcNow;
        if (status == CriticalCareBookingStatus.Confirmed)
        {
            if (booking.IcuRoom.Status == CriticalCareResourceStatus.Maintenance)
                throw new AppException("Cannot confirm a booking for a room under maintenance.");
            if (booking.IcuRoom.Status == CriticalCareResourceStatus.Occupied &&
                booking.IcuRoom.CurrentPatientId != booking.PatientId)
            {
                throw new AppException("ICU room is already occupied.");
            }

            booking.IcuRoom.Status = CriticalCareResourceStatus.Occupied;
            booking.IcuRoom.CurrentPatientId = booking.PatientId;
            booking.IcuRoom.UpdatedAt = now;
        }
        else if (status is CriticalCareBookingStatus.Completed or CriticalCareBookingStatus.Cancelled)
        {
            if (booking.IcuRoom.CurrentPatientId == booking.PatientId)
                booking.IcuRoom.CurrentPatientId = null;
            booking.IcuRoom.Status = CriticalCareResourceStatus.Available;
            booking.IcuRoom.UpdatedAt = now;
        }

        booking.Status = status;
        booking.RejectionReason = status == CriticalCareBookingStatus.Rejected
            ? rejectionReason?.Trim()
            : null;
        booking.UpdatedAt = now;
    }

    private void ApplyIncubatorBookingStatus(
        IncubatorBooking booking,
        CriticalCareBookingStatus status,
        string? rejectionReason)
    {
        if (booking.Status == CriticalCareBookingStatus.Completed && status != CriticalCareBookingStatus.Completed)
            throw new AppException("Completed bookings cannot be changed.");

        var now = DateTime.UtcNow;
        if (status == CriticalCareBookingStatus.Confirmed)
        {
            if (booking.Incubator.Status == CriticalCareResourceStatus.Maintenance)
                throw new AppException("Cannot confirm a booking for an incubator under maintenance.");
            if (booking.Incubator.Status == CriticalCareResourceStatus.Occupied &&
                booking.Incubator.CurrentPatientId != booking.PatientId)
            {
                throw new AppException("Incubator is already occupied.");
            }

            booking.Incubator.Status = CriticalCareResourceStatus.Occupied;
            booking.Incubator.CurrentPatientId = booking.PatientId;
            booking.Incubator.UpdatedAt = now;
        }
        else if (status is CriticalCareBookingStatus.Completed or CriticalCareBookingStatus.Cancelled)
        {
            if (booking.Incubator.CurrentPatientId == booking.PatientId)
                booking.Incubator.CurrentPatientId = null;
            booking.Incubator.Status = CriticalCareResourceStatus.Available;
            booking.Incubator.UpdatedAt = now;
        }

        booking.Status = status;
        booking.RejectionReason = status == CriticalCareBookingStatus.Rejected
            ? rejectionReason?.Trim()
            : null;
        booking.UpdatedAt = now;
    }

    private async Task<Patient> ResolvePatientAsync(
        int? requestedPatientId,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct)
    {
        if (isPatient)
            return await GetPatientByUserIdAsync(callerUserId, ct);

        if (!requestedPatientId.HasValue)
            throw new AppException("PatientId is required.");

        var patient = await _db.Patients
            .Include(p => p.User)
            .FirstOrDefaultAsync(p => p.PatientId == requestedPatientId.Value, ct)
            ?? throw new NotFoundException("Patient not found.");

        if (isAdmin)
            return patient;

        if (isDoctor)
        {
            var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
            if (patient.DoctorId == doctor.DoctorId)
                return patient;
        }

        throw new ForbiddenException("You are not allowed to book this resource for this patient.");
    }

    private async Task<int?> ResolveDoctorIdAsync(
        string callerUserId,
        bool isDoctor,
        Patient patient,
        CancellationToken ct)
    {
        if (!isDoctor)
            return null;

        var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
        if (patient.DoctorId != doctor.DoctorId)
            throw new ForbiddenException("You are not allowed to book this resource for this patient.");

        return doctor.DoctorId;
    }

    private async Task EnsureCanViewIcuBookingAsync(
        IcuBooking booking,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct)
    {
        if (isAdmin)
            return;

        if (isPatient)
        {
            var patient = await GetPatientByUserIdAsync(callerUserId, ct);
            if (booking.PatientId == patient.PatientId)
                return;
        }

        if (isDoctor)
        {
            var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
            if (booking.DoctorId == doctor.DoctorId || booking.Patient.DoctorId == doctor.DoctorId)
                return;
        }

        throw new ForbiddenException("You are not allowed to access this ICU booking.");
    }

    private async Task EnsureCanViewIncubatorBookingAsync(
        IncubatorBooking booking,
        string callerUserId,
        bool isAdmin,
        bool isDoctor,
        bool isPatient,
        CancellationToken ct)
    {
        if (isAdmin)
            return;

        if (isPatient)
        {
            var patient = await GetPatientByUserIdAsync(callerUserId, ct);
            if (booking.PatientId == patient.PatientId)
                return;
        }

        if (isDoctor)
        {
            var doctor = await GetDoctorByUserIdAsync(callerUserId, ct);
            if (booking.DoctorId == doctor.DoctorId || booking.Patient.DoctorId == doctor.DoctorId)
                return;
        }

        throw new ForbiddenException("You are not allowed to access this incubator booking.");
    }

    private async Task<Patient> GetPatientByUserIdAsync(string userId, CancellationToken ct) =>
        await _db.Patients.Include(p => p.User).FirstOrDefaultAsync(p => p.UserId == userId, ct)
        ?? throw new ForbiddenException("Caller is not a registered patient.");

    private async Task<Doctor> GetDoctorByUserIdAsync(string userId, CancellationToken ct) =>
        await _db.Doctors.AsNoTracking().FirstOrDefaultAsync(d => d.UserId == userId, ct)
        ?? throw new ForbiddenException("Caller is not a registered doctor.");

    private static string CleanRequired(string? value, string fieldName, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
            throw new AppException($"{fieldName} is required.");

        var trimmed = value.Trim();
        if (trimmed.Length > maxLength)
            throw new AppException($"{fieldName} must be {maxLength} characters or fewer.");

        return trimmed;
    }

    private static string? CleanOptional(string? value, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
            return null;

        var trimmed = value.Trim();
        return trimmed.Length <= maxLength ? trimmed : trimmed[..maxLength];
    }

    private static IcuRoomDto MapIcuRoom(IcuRoom room) => new()
    {
        Id = room.Id,
        RoomNumber = room.RoomNumber,
        Floor = room.Floor,
        BedNumber = room.BedNumber,
        IcuType = room.IcuType.ToString(),
        Status = room.Status.ToString(),
        HasVentilator = room.HasVentilator,
        HasMonitor = room.HasMonitor,
        HasOxygen = room.HasOxygen,
        Notes = room.Notes,
        CurrentPatientId = room.CurrentPatientId,
        CurrentPatientName = room.CurrentPatient?.User.FullName,
        PricePerDay = room.PricePerDay,
        LastCleanedAt = room.LastCleanedAt
    };

    private static IcuBookingDto MapIcuBooking(IcuBooking booking) => new()
    {
        Id = booking.Id,
        IcuRoomId = booking.IcuRoomId,
        IcuRoomNumber = booking.IcuRoom.RoomNumber,
        PatientId = booking.PatientId,
        PatientName = booking.Patient.User.FullName,
        DoctorId = booking.DoctorId,
        DoctorName = booking.Doctor?.User.FullName,
        StartDate = booking.StartDate,
        EndDate = booking.EndDate,
        Reason = booking.Reason,
        Urgency = booking.Urgency.ToString(),
        Status = booking.Status.ToString(),
        RejectionReason = booking.RejectionReason,
        CreatedAt = booking.CreatedAt
    };

    private static NeonatalIncubatorDto MapIncubator(NeonatalIncubator incubator) => new()
    {
        Id = incubator.Id,
        IncubatorNumber = incubator.IncubatorNumber,
        RoomNumber = incubator.RoomNumber,
        Floor = incubator.Floor,
        IncubatorType = incubator.IncubatorType.ToString(),
        Status = incubator.Status.ToString(),
        HasOxygenSupport = incubator.HasOxygenSupport,
        HasPhototherapy = incubator.HasPhototherapy,
        HasVentilatorSupport = incubator.HasVentilatorSupport,
        WeightRange = incubator.WeightRange,
        Notes = incubator.Notes,
        CurrentPatientId = incubator.CurrentPatientId,
        CurrentPatientName = incubator.CurrentPatient?.User.FullName,
        PricePerDay = incubator.PricePerDay,
        LastCleanedAt = incubator.LastCleanedAt
    };

    private static IncubatorBookingDto MapIncubatorBooking(IncubatorBooking booking) => new()
    {
        Id = booking.Id,
        IncubatorId = booking.IncubatorId,
        IncubatorNumber = booking.Incubator.IncubatorNumber,
        IncubatorRoomNumber = booking.Incubator.RoomNumber,
        PatientId = booking.PatientId,
        PatientName = booking.Patient.User.FullName,
        DoctorId = booking.DoctorId,
        DoctorName = booking.Doctor?.User.FullName,
        BabyName = booking.BabyName,
        BabyAgeDays = booking.BabyAgeDays,
        BabyWeight = booking.BabyWeight,
        StartDate = booking.StartDate,
        EndDate = booking.EndDate,
        Reason = booking.Reason,
        Urgency = booking.Urgency.ToString(),
        Status = booking.Status.ToString(),
        RejectionReason = booking.RejectionReason,
        CreatedAt = booking.CreatedAt
    };
}
