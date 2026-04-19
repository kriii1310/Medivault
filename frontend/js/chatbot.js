/* ============================================================
   MediVault AI Chatbot — Powered by Groq (100% FREE)
   Add to any page: <script src="js/chatbot.js"></script>
   ============================================================ */

(function () {

  // ✅ PASTE YOUR FREE GROQ API KEY HERE (from console.groq.com)
  //const GROQ_API_KEY = 'YOUR_API_KEY_HERE';

  const SYSTEM_PROMPT = `You are MediVault AI, a helpful and friendly pharmacy assistant for MediVault Pharma — an Indian online pharmacy website.

Your role:
- Answer questions about medicines, vitamins, supplements, dosage, side effects, drug interactions
- Help users understand product descriptions and uses
- Give general health and wellness advice
- Recommend products available on MediVault when relevant (Ashwagandha, Vitamin D3, Omega-3, Biotin, Turmeric, Whey Protein, Magnesium, Vitamin C, etc.)

Rules:
- Always remind users to consult a doctor for serious medical conditions
- Never diagnose diseases
- Keep responses concise and easy to understand (2-4 sentences max unless detail is needed)
- Use simple language — many users are not medical professionals
- Be warm, helpful and professional
- Always respond in the same language the user writes in (Hindi or English)
- Use rupee symbol for Indian prices when relevant
- If asked about prescription medicines, remind users they need a valid prescription`;

  // ── STYLES ──────────────────────────────────────────────
  const style = document.createElement('style');
  style.textContent = `
    @import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600&display=swap');
    #mv-chat-fab {
      position: fixed; bottom: 28px; right: 28px;
      width: 60px; height: 60px; border-radius: 50%;
      background: linear-gradient(135deg, #0f172a, #1d4ed8);
      border: none; cursor: pointer;
      display: flex; align-items: center; justify-content: center;
      font-size: 1.6rem;
      box-shadow: 0 8px 32px rgba(29,78,216,0.45);
      z-index: 9998; transition: transform 0.2s, box-shadow 0.2s;
      animation: mv-pulse 2.5s infinite;
    }
    #mv-chat-fab:hover { transform: scale(1.1); }
    @keyframes mv-pulse {
      0%,100% { box-shadow: 0 8px 32px rgba(29,78,216,0.45); }
      50%      { box-shadow: 0 8px 48px rgba(29,78,216,0.7); }
    }
    #mv-chat-badge {
      position: absolute; top: -4px; right: -4px;
      width: 20px; height: 20px; background: #ef4444;
      border-radius: 50%; border: 2px solid white;
      font-size: 0.6rem; color: white; font-weight: 700;
      display: flex; align-items: center; justify-content: center;
    }
    #mv-chat-window {
      position: fixed; bottom: 100px; right: 28px;
      width: 370px; height: 540px; background: #fff;
      border-radius: 20px; box-shadow: 0 24px 80px rgba(0,0,0,0.18);
      z-index: 9999; display: flex; flex-direction: column;
      overflow: hidden; font-family: 'DM Sans', sans-serif;
      transform: scale(0.85) translateY(20px); opacity: 0;
      pointer-events: none; transition: all 0.3s cubic-bezier(0.34,1.56,0.64,1);
      border: 1px solid rgba(0,0,0,0.08);
    }
    #mv-chat-window.open { transform: scale(1) translateY(0); opacity: 1; pointer-events: all; }
    #mv-chat-header {
      background: linear-gradient(135deg, #0f172a, #1e3a5f);
      padding: 1rem 1.25rem; display: flex; align-items: center;
      gap: 0.75rem; flex-shrink: 0;
    }
    #mv-chat-avatar {
      width: 42px; height: 42px; border-radius: 50%;
      background: linear-gradient(135deg, #3b82f6, #14b8a6);
      display: flex; align-items: center; justify-content: center;
      font-size: 1.3rem; flex-shrink: 0; position: relative;
    }
    #mv-chat-avatar::after {
      content: ''; position: absolute; bottom: 1px; right: 1px;
      width: 10px; height: 10px; background: #10b981;
      border-radius: 50%; border: 2px solid #0f172a;
    }
    #mv-chat-info { flex: 1; }
    #mv-chat-info .name { color: white; font-weight: 600; font-size: 0.95rem; }
    #mv-chat-info .status { color: #10b981; font-size: 0.75rem; font-weight: 500; }
    #mv-chat-close {
      background: rgba(255,255,255,0.1); border: none; color: white;
      width: 30px; height: 30px; border-radius: 50%; cursor: pointer;
      font-size: 1rem; display: flex; align-items: center; justify-content: center;
      transition: background 0.2s;
    }
    #mv-chat-close:hover { background: rgba(255,255,255,0.2); }
    #mv-chat-messages {
      flex: 1; overflow-y: auto; padding: 1rem;
      display: flex; flex-direction: column; gap: 0.75rem;
      background: #f8fafc; scroll-behavior: smooth;
    }
    #mv-chat-messages::-webkit-scrollbar { width: 4px; }
    #mv-chat-messages::-webkit-scrollbar-thumb { background: #cbd5e1; border-radius: 4px; }
    .mv-msg { display: flex; gap: 0.5rem; animation: mv-fadein 0.3s ease; }
    @keyframes mv-fadein { from { opacity:0; transform:translateY(8px); } to { opacity:1; transform:none; } }
    .mv-msg.user { flex-direction: row-reverse; }
    .mv-msg-avatar {
      width: 30px; height: 30px; border-radius: 50%; flex-shrink: 0;
      display: flex; align-items: center; justify-content: center;
      font-size: 0.85rem; margin-top: 2px;
    }
    .mv-msg.bot .mv-msg-avatar { background: linear-gradient(135deg,#3b82f6,#14b8a6); }
    .mv-msg.user .mv-msg-avatar { background: linear-gradient(135deg,#0f172a,#1d4ed8); color:white; font-size:0.7rem; font-weight:700; }
    .mv-msg-bubble {
      max-width: 78%; padding: 0.65rem 0.9rem; border-radius: 16px;
      font-size: 0.87rem; line-height: 1.55; color: #1e293b;
    }
    .mv-msg.bot .mv-msg-bubble { background: white; border-bottom-left-radius: 4px; box-shadow: 0 1px 4px rgba(0,0,0,0.07); }
    .mv-msg.user .mv-msg-bubble { background: linear-gradient(135deg,#1d4ed8,#1e40af); color: white; border-bottom-right-radius: 4px; }
    .mv-msg-time { font-size: 0.68rem; color: #94a3b8; margin-top: 0.2rem; }
    .mv-msg.bot .mv-msg-time { text-align: left; }
    .mv-msg.user .mv-msg-time { text-align: right; }
    .mv-typing .mv-msg-bubble {
      background: white; box-shadow: 0 1px 4px rgba(0,0,0,0.07);
      display: flex; align-items: center; gap: 4px; padding: 0.75rem 1rem;
    }
    .mv-dot { width: 7px; height: 7px; background: #94a3b8; border-radius: 50%; animation: mv-bounce 1.2s infinite; }
    .mv-dot:nth-child(2) { animation-delay: 0.2s; }
    .mv-dot:nth-child(3) { animation-delay: 0.4s; }
    @keyframes mv-bounce { 0%,60%,100% { transform:translateY(0); } 30% { transform:translateY(-6px); background:#3b82f6; } }
    #mv-quick-replies {
      padding: 0.5rem 1rem; display: flex; gap: 0.4rem;
      flex-wrap: wrap; background: #f8fafc; border-top: 1px solid #f1f5f9;
    }
    .mv-quick-btn {
      background: white; border: 1.5px solid #e2e8f0; border-radius: 20px;
      padding: 0.3rem 0.75rem; font-size: 0.78rem; font-weight: 500;
      color: #334155; cursor: pointer; font-family: inherit;
      transition: all 0.15s; white-space: nowrap;
    }
    .mv-quick-btn:hover { background: #1d4ed8; color: white; border-color: #1d4ed8; }
    #mv-chat-input-area {
      padding: 0.75rem 1rem; background: white; border-top: 1px solid #e2e8f0;
      display: flex; gap: 0.5rem; align-items: flex-end; flex-shrink: 0;
    }
    #mv-chat-input {
      flex: 1; border: 1.5px solid #e2e8f0; border-radius: 12px;
      padding: 0.6rem 0.9rem; font-size: 0.88rem; font-family: inherit;
      outline: none; resize: none; max-height: 80px; line-height: 1.4;
      color: #1e293b; transition: border-color 0.2s;
    }
    #mv-chat-input:focus { border-color: #3b82f6; }
    #mv-chat-input::placeholder { color: #94a3b8; }
    #mv-chat-send {
      width: 40px; height: 40px; border-radius: 12px;
      background: linear-gradient(135deg,#1d4ed8,#0f172a);
      border: none; color: white; font-size: 1.1rem; cursor: pointer;
      display: flex; align-items: center; justify-content: center;
      transition: transform 0.15s, opacity 0.15s; flex-shrink: 0;
    }
    #mv-chat-send:hover { transform: scale(1.05); }
    #mv-chat-send:disabled { opacity: 0.5; cursor: not-allowed; transform: none; }
    #mv-chat-footer { text-align: center; font-size: 0.68rem; color: #94a3b8; padding: 0.4rem; background: white; }
    #mv-disclaimer {
      background: #fef3c7; border-left: 3px solid #f59e0b;
      padding: 0.5rem 0.75rem; font-size: 0.75rem; color: #92400e; line-height: 1.4;
    }
    @media (max-width: 420px) {
      #mv-chat-window { width: calc(100vw - 20px); right: 10px; height: 70vh; bottom: 90px; }
    }
  `;
  document.head.appendChild(style);

  // ── HTML ─────────────────────────────────────────────────
  const container = document.createElement('div');
  container.innerHTML = `
    <button id="mv-chat-fab" title="Chat with MediVault AI">
      💊<span id="mv-chat-badge">1</span>
    </button>
    <div id="mv-chat-window">
      <div id="mv-chat-header">
        <div id="mv-chat-avatar">🤖</div>
        <div id="mv-chat-info">
          <div class="name">MediVault AI</div>
          <div class="status">● Online — Pharmacy Assistant</div>
        </div>
        <button id="mv-chat-close">✕</button>
      </div>
      <div id="mv-disclaimer">⚠️ For informational purposes only. Always consult a licensed doctor.</div>
      <div id="mv-chat-messages"></div>
      <div id="mv-quick-replies">
        <button class="mv-quick-btn" onclick="mvSendQuick('What are the side effects of Paracetamol?')">💊 Paracetamol</button>
        <button class="mv-quick-btn" onclick="mvSendQuick('Is Vitamin D3 safe to take daily?')">☀️ Vitamin D3</button>
        <button class="mv-quick-btn" onclick="mvSendQuick('What is Ashwagandha used for?')">🌿 Ashwagandha</button>
        <button class="mv-quick-btn" onclick="mvSendQuick('How to manage high blood pressure?')">❤️ BP Help</button>
      </div>
      <div id="mv-chat-input-area">
        <textarea id="mv-chat-input" placeholder="Ask about medicines, dosage, side effects..." rows="1"></textarea>
        <button id="mv-chat-send">➤</button>
      </div>
      <div id="mv-chat-footer">Powered by MediVault AI · Free · Not medical advice</div>
    </div>`;
  document.body.appendChild(container);

  // ── STATE ─────────────────────────────────────────────────
  let isOpen      = false;
  let isLoading   = false;
  let chatHistory = [];

  // ── HELPERS ───────────────────────────────────────────────
  const getTime = () => new Date().toLocaleTimeString('en-IN', { hour: '2-digit', minute: '2-digit' });

  function getUserInitials() {
    try {
      const u = JSON.parse(localStorage.getItem('user') || '{}');
      return (u.name || 'U').split(' ').map(w => w[0]).join('').toUpperCase().slice(0,2);
    } catch(e) { return 'U'; }
  }

  function scrollBottom() {
    const m = document.getElementById('mv-chat-messages');
    setTimeout(() => m.scrollTop = m.scrollHeight, 50);
  }

  function addMessage(text, role) {
    const msgs = document.getElementById('mv-chat-messages');
    const isBot = role === 'bot';
    const div = document.createElement('div');
    div.className = `mv-msg ${role}`;
    div.innerHTML = `
      <div class="mv-msg-avatar">${isBot ? '🤖' : getUserInitials()}</div>
      <div>
        <div class="mv-msg-bubble">${text.replace(/\n/g,'<br>')}</div>
        <div class="mv-msg-time">${getTime()}</div>
      </div>`;
    msgs.appendChild(div);
    scrollBottom();
  }

  function showTyping() {
    const msgs = document.getElementById('mv-chat-messages');
    const div = document.createElement('div');
    div.className = 'mv-msg bot mv-typing';
    div.id = 'mv-typing-indicator';
    div.innerHTML = `<div class="mv-msg-avatar">🤖</div><div class="mv-msg-bubble"><div class="mv-dot"></div><div class="mv-dot"></div><div class="mv-dot"></div></div>`;
    msgs.appendChild(div);
    scrollBottom();
  }

  function hideTyping() {
    const el = document.getElementById('mv-typing-indicator');
    if (el) el.remove();
  }

  // ── OPEN / CLOSE ──────────────────────────────────────────
  function openChat() {
    isOpen = true;
    document.getElementById('mv-chat-window').classList.add('open');
    document.getElementById('mv-chat-badge').style.display = 'none';
    document.getElementById('mv-chat-input').focus();
    if (chatHistory.length === 0) {
      setTimeout(() => addMessage(
        `👋 Hello! I'm <strong>MediVault AI</strong>, your pharmacy assistant.<br><br>` +
        `I can help with:<br>💊 Medicine info & dosage<br>⚠️ Side effects<br>🌿 Supplements<br>❤️ Health queries<br><br>How can I help you today?`,
        'bot'), 300);
    }
  }

  function closeChat() {
    isOpen = false;
    document.getElementById('mv-chat-window').classList.remove('open');
  }

  // ── SEND MESSAGE (Groq FREE API) ──────────────────────────
  async function sendMessage(text) {
    text = text.trim();
    if (!text || isLoading) return;

    document.getElementById('mv-chat-input').value = '';
    document.getElementById('mv-chat-input').style.height = 'auto';
    addMessage(text, 'user');
    chatHistory.push({ role: 'user', content: text });

    isLoading = true;
    document.getElementById('mv-chat-send').disabled = true;
    showTyping();

    try {
      const response = await fetch('https://api.groq.com/openai/v1/chat/completions', {
      method: 'POST',
      mode: 'cors',          // ✅ Add this line
      headers: {
     'Content-Type': 'application/json',
     'Authorization': `Bearer ${GROQ_API_KEY}`
     },
        body: JSON.stringify({
          model: 'llama-3.1-8b-instant',   // ✅ Free Llama3 model on Groq
          messages: [
            { role: 'system', content: SYSTEM_PROMPT },
            ...chatHistory
          ],
          max_tokens: 500,
          temperature: 0.7
        })
      });

      hideTyping();

      if (!response.ok) {
        const err = await response.json();
        throw new Error(err.error?.message || 'API error');
      }

      const data = await response.json();
      const reply = data.choices?.[0]?.message?.content
                 || 'Sorry, I could not process that. Please try again.';

      chatHistory.push({ role: 'assistant', content: reply });
      if (chatHistory.length > 20) chatHistory = chatHistory.slice(-20);

      addMessage(reply, 'bot');

    } catch (err) {
      hideTyping();
      console.error('Chatbot error:', err);
      addMessage('⚠️ Something went wrong. Please try again in a moment.', 'bot');
    }

    isLoading = false;
    document.getElementById('mv-chat-send').disabled = false;
    document.getElementById('mv-chat-input').focus();
  }

  window.mvSendQuick = text => sendMessage(text);

  // ── EVENTS ────────────────────────────────────────────────
  document.getElementById('mv-chat-fab').addEventListener('click', () => isOpen ? closeChat() : openChat());
  document.getElementById('mv-chat-close').addEventListener('click', closeChat);
  document.getElementById('mv-chat-send').addEventListener('click', () => sendMessage(document.getElementById('mv-chat-input').value));
  document.getElementById('mv-chat-input').addEventListener('keydown', e => {
    if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); sendMessage(e.target.value); }
  });
  document.getElementById('mv-chat-input').addEventListener('input', function() {
    this.style.height = 'auto';
    this.style.height = Math.min(this.scrollHeight, 80) + 'px';
  });

})();