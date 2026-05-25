namespace SPFS.Infrastructure.Services.MedicalChat;

public class ChatbotOptions
{
    public const string SectionName = "Chatbot";

    public string Provider { get; set; } = "Claude";
    public string ApiKey { get; set; } = string.Empty;
    public string Model { get; set; } = "claude-sonnet-4-5-20250929";
    public string BaseUrl { get; set; } = "https://api.anthropic.com/v1/messages";
    public int MaxTokens { get; set; } = 1200;
    public string AnthropicVersion { get; set; } = "2023-06-01";
    public string EmergencyPhoneNumber { get; set; } = "123";
}
