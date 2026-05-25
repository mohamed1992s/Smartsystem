namespace SPFS.Application.DTOs.Doctor;

public class DoctorSpecialtiesResponseDto
{
    public IReadOnlyList<DoctorSpecialtyDto> Specialties { get; set; } =
        Array.Empty<DoctorSpecialtyDto>();
}

public class DoctorSpecialtyDto
{
    public string Name { get; set; } = string.Empty;
    public string? NameAr { get; set; }
    public string? Description { get; set; }
    public string? DescriptionAr { get; set; }
    public int DoctorCount { get; set; }
    public string? Icon { get; set; }
}

public class DoctorsResponseDto
{
    public IReadOnlyList<DoctorDirectoryItemDto> Doctors { get; set; } =
        Array.Empty<DoctorDirectoryItemDto>();
}

public class DoctorDirectoryItemDto
{
    public string Id { get; set; } = string.Empty;
    public int DoctorId { get; set; }
    public string UserId { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string PhoneNumber { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public string Specialty { get; set; } = string.Empty;
    public string Specialization { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }
    public int? ExperienceYears { get; set; }
    public string? Bio { get; set; }
}
