using System.ComponentModel.DataAnnotations;
using SPFS.Domain.Enums;

namespace SPFS.Application.DTOs.Admin;

public class CreatePatientDto
{
    [Required] public string FullName { get; set; } = string.Empty;
    [Required, EmailAddress] public string Email { get; set; } = string.Empty;
    [Required, MinLength(6)] public string Password { get; set; } = string.Empty;
    [Required] public DateTime DateOfBirth { get; set; }
    [Required] public Gender Gender { get; set; }
    [Required, Phone] public string PhoneNumber { get; set; } = string.Empty;
    [Required] public int AssignedDoctorId { get; set; }
    [Required] public DateTime DischargeDate { get; set; }
    [Required] public string Diagnosis { get; set; } = string.Empty;
}
