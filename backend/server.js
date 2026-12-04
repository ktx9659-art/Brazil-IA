
import express from "express";
import cors from "cors";
import helmet from "helmet";
import rateLimit from "express-rate-limit";

const app = express();
const port = process.env.PORT || 3000;
const apiKey = process.env.GEMINI_API_KEY;

app.use(helmet());
app.use(cors());
app.use(express.json({ limit: "64kb" }));

app.use(rateLimit({
  windowMs: 60 * 1000,
  limit: 20
}));

app.get("/health", (req, res) => {
  res.json({ ok: true, service: "Brazil IA API" });
});

app.post("/chat", async (req, res) => {
  try {
    if (!apiKey) {
      console.error("[Brazil IA] GEMINI_API_KEY não está configurada no Render.");
      return res.status(503).json({
        error: "Servidor ainda não configurado."
      });
    }

    const messages = req.body?.messages;

    if (!Array.isArray(messages) || messages.length === 0 || messages.length > 20) {
      return res.status(400).json({
        error: "Mensagens inválidas."
      });
    }

    const contents = messages.map(item => {
      if (!item || !["user", "assistant"].includes(item.role) ||
          typeof item.text !== "string" || !item.text.trim() ||
          item.text.length > 8000) {
        throw new Error("Mensagem inválida.");
      }

      return {
        role: item.role === "assistant" ? "model" : "user",
        parts: [{ text: item.text.trim() }]
      };
    });

    const response = await fetch(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent",
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-goog-api-key": apiKey
        },
        body: JSON.stringify({
          systemInstruction: {
            parts: [{
              text: "Você é a Brazil IA, uma assistente prestativa que conversa em português do Brasil. Ajude com estudos, matemática, história, ciências, programação e tecnologia. Seja clara e honesta."
            }]
          },
          contents,
          generationConfig: {
            temperature: 0.7,
            maxOutputTokens: 1200
          }
        })
      }
    );

    let data;

    try {
      data = await response.json();
    } catch {
      console.error(
        "[Brazil IA] Gemini retornou uma resposta que não é JSON. HTTP:",
        response.status
      );

      return res.status(502).json({
        error: "O serviço de IA retornou uma resposta inválida."
      });
    }

    if (!response.ok) {
      console.error("[Brazil IA] Erro do Gemini:", JSON.stringify({
        httpStatus: response.status,
        status: data?.error?.status || null,
        message: data?.error?.message || "Sem mensagem de erro"
      }));

      return res.status(502).json({
        error: "O serviço de IA não conseguiu responder.",
        code: data?.error?.status || `HTTP_${response.status}`
      });
    }

    const reply = data?.candidates?.[0]?.content?.parts
      ?.map(part => part.text || "")
      .join("")
      .trim();

    if (!reply) {
      console.error("[Brazil IA] Gemini respondeu sem texto:", JSON.stringify({
        finishReason: data?.candidates?.[0]?.finishReason || null,
        promptFeedback: data?.promptFeedback || null
      }));

      return res.status(502).json({
        error: "A IA não retornou uma resposta."
      });
    }

    res.json({ reply });

  } catch (error) {
    console.error(
      "[Brazil IA] Erro interno:",
      error?.message || "Erro desconhecido"
    );

    res.status(500).json({
      error: "Não foi possível processar a mensagem."
    });
  }
});

app.listen(port, "0.0.0.0", () => {
  console.log("Brazil IA API iniciada na porta " + port);
});
