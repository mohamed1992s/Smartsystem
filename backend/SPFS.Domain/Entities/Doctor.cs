namespace SPFS.Domain.Entities;

public class Doctor
{
    public int DoctorId { get; set; }

    public string UserId { get; set; } = string.Empty;
    public ApplicationUser User { get; set; } = null!;

    public string Specialization { get; set; } = string.Empty;
    public string PhoneNumber { get; set; } = string.Empty;

    // One Doctor → Many Patients
    public ICollection<Patient> Patients { get; set; } = new List<Patient>();
    public ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();
    public ICollection<Prescription> Prescriptions { get; set; } = new List<Prescription>();
    public ICollection<MedicalArticle> MedicalArticles { get; set; } = new List<MedicalArticle>();
}
