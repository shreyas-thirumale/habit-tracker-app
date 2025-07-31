# AI Agent Setup Guide

## Overview
The Habit Tracker app now includes an advanced AI agent that provides personalized coaching based on your selected coach persona (David Goggins, Soft Coach, Carl Sagan, Faith Coach).

## Features

### 🤖 **AI Agent Capabilities**
- **Conversational AI**: Real-time chat with your coach
- **Context Awareness**: Remembers your goals, habits, and progress
- **Personality-Driven**: Each coach has a unique communication style
- **Fallback System**: Works offline with rule-based responses
- **Conversation History**: Saves chat history locally

### 🎯 **Coach Personalities**
- **David Goggins**: Intense, motivational, pushes limits
- **Soft Coach**: Gentle, compassionate, self-care focused
- **Carl Sagan**: Scientific, philosophical, wonder-inspired
- **Faith Coach**: Spiritual, uplifting, faith-based guidance

## Setup Instructions

### 1. **Optional: OpenAI API Key**
For enhanced AI responses, you can add an OpenAI API key:

1. Get an API key from [OpenAI Platform](https://platform.openai.com/api-keys)
2. Create a `.env` file in the `frontend` directory
3. Add your API key:
   ```
   OPENAI_API_KEY=your_actual_api_key_here
   ```

**Note**: The AI agent works perfectly without an API key using intelligent fallback responses.

### 2. **Install Dependencies**
Run the following command to install required packages:
```bash
flutter pub get
```

### 3. **Usage**
1. Navigate to the "Chat" tab in the app
2. Your coach will greet you based on your personality test results
3. Start chatting! The AI will respond in your coach's unique style
4. Conversations are automatically saved

## Technical Details

### **AI Service Architecture**
- **Primary**: OpenAI GPT-3.5-turbo for dynamic responses
- **Fallback**: Rule-based responses for offline functionality
- **Context**: Integrates with user data from Firestore
- **Storage**: Local conversation history using SharedPreferences

### **Message Flow**
1. User sends message
2. System fetches user context from Firestore
3. AI generates personalized response
4. Response is displayed and saved locally
5. Fallback to rule-based if AI unavailable

### **Coach System Prompts**
Each coach has a unique system prompt that defines their personality:
- **David Goggins**: Focuses on mental toughness and discipline
- **Soft Coach**: Emphasizes self-compassion and gentle progress
- **Carl Sagan**: Inspires through scientific wonder and curiosity
- **Faith Coach**: Provides spiritual guidance and encouragement

## Troubleshooting

### **Common Issues**
1. **No AI responses**: Check internet connection or API key
2. **Fallback responses**: Normal behavior when AI is unavailable
3. **Conversation not saving**: Check app permissions

### **Performance**
- AI responses typically take 1-3 seconds
- Fallback responses are instant
- Conversation history loads quickly

## Future Enhancements
- Voice chat capabilities
- Image generation for motivation
- Advanced habit recommendations
- Multi-language support
- Integration with more AI models

---

**The AI agent is designed to work seamlessly with or without an API key, ensuring all users have access to personalized coaching!** 