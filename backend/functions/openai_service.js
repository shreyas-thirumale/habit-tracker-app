const axios = require('axios');

async function getCoachResponse(messages, coachType, apiKey) {
  const systemMessage = { role: 'system', content: `You are ${coachType}` };

  const response = await axios.post(
    'https://api.openai.com/v1/chat/completions',
    {
      model: 'gpt-4o-mini',
      messages: [systemMessage, ...messages],
      temperature: 0.8,
    },
    {
      headers: {
        Authorization: `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
    }
  );

  return response.data.choices[0].message.content;
}

module.exports = { getCoachResponse };
