namespace SPFS.API.Hubs;

public static class EmergencyHubEvents
{
    public const string ReceiveEmergencyAlert = nameof(ReceiveEmergencyAlert);
    public const string EmergencyStatusChanged = nameof(EmergencyStatusChanged);
}

public static class EmergencyHubGroups
{
    public const string Doctors = nameof(Doctors);
    public const string RapidResponseTeam = "RRT";

    public static string Patient(int patientId) => $"Patient:{patientId}";
}
