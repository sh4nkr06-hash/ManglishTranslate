import express from "express";

const app = express();
app.use(express.json({ limit: "8kb" }));

const apiKey = process.env.OPENAI_API_KEY;
const model = process.env.OPENAI_MODEL || "gpt-4.1-mini";

app.post("/translate", async (req, res) => {
  const text = typeof req.body?.text === "string" ? req.body.text.trim() : "";
  if (!text || text.length > 500) {
    return res.status(400).json({ error: "Provide text between 1 and 500 characters." });
  }
  if (!apiKey) return res.status(503).json({ error: "Translation service is not configured." });

  try {
    const response = await fetch("https://api.openai.com/v1/responses", {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${apiKey}`,
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        model,
        instructions: "Translate informal Manglish (Malayalam written using English/Latin letters) into natural, concise English. Preserve the speaker's meaning and tone. Do not explain. Return only the English translation. If the input is already English, return it unchanged.",
        input: text,
        max_output_tokens: 180
      })
    });

    const data = await response.json();
    if (!response.ok) {
      console.error("Translation provider error:", data);
      return res.status(502).json({ error: "Translation provider request failed." });
    }

    const translation = (data.output || [])
      .flatMap(item => item.content || [])
      .filter(part => part.type === "output_text")
      .map(part => part.text)
      .join("")
      .trim();

    if (!translation) return res.status(502).json({ error: "No translation returned." });
    res.json({ translation });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Translation service unavailable." });
  }
});

const port = Number(process.env.PORT || 3000);
app.listen(port, () => console.log(`Manglish Translate backend listening on ${port}`));
