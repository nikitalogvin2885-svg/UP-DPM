(() => {
  const form = document.getElementById('loginForm');
  const errorBox = document.getElementById('errorBox');
  const lockBox = document.getElementById('lockBox');
  const captchaBlock = document.getElementById('captchaBlock');
  const canvas = document.getElementById('captchaCanvas');
  const captchaInput = document.getElementById('captchaInput');
  const btnLogin = document.getElementById('btnLogin');
  let needCaptcha = false;
  let captchaCode = '';

  function showError(msg) {
    errorBox.textContent = msg;
    errorBox.classList.remove('hidden');
  }
  function hideError() { errorBox.classList.add('hidden'); }

  function drawCaptcha(code) {
    captchaCode = code;
    const ctx = canvas.getContext('2d');
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    // noise background
    ctx.fillStyle = '#f0f0f0';
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    for (let i = 0; i < 40; i++) {
      ctx.strokeStyle = `rgba(${Math.random()*150},${Math.random()*150},${Math.random()*150},0.4)`;
      ctx.beginPath();
      ctx.moveTo(Math.random() * 200, Math.random() * 60);
      ctx.lineTo(Math.random() * 200, Math.random() * 60);
      ctx.stroke();
    }
    // overlapping / offset characters
    const fonts = ['bold 28px Comic Sans MS', 'bold 26px Arial', 'italic 30px Comic Sans MS'];
    for (let i = 0; i < code.length; i++) {
      ctx.save();
      const x = 20 + i * 42 + (Math.random() * 10 - 5);
      const y = 30 + (Math.random() * 16 - 8);
      const angle = (Math.random() * 40 - 20) * Math.PI / 180;
      ctx.translate(x, y);
      ctx.rotate(angle);
      ctx.font = fonts[i % fonts.length];
      ctx.fillStyle = `rgb(${40 + Math.random()*80},${80 + Math.random()*60},${40})`;
      ctx.fillText(code[i], 0, 10);
      // strike-through some
      if (Math.random() > 0.4) {
        ctx.strokeStyle = '#333';
        ctx.lineWidth = 1.5;
        ctx.beginPath();
        ctx.moveTo(-2, 4);
        ctx.lineTo(18, 4);
        ctx.stroke();
      }
      ctx.restore();
    }
    // more noise dots
    for (let i = 0; i < 60; i++) {
      ctx.fillStyle = `rgba(0,0,0,${Math.random()*0.3})`;
      ctx.fillRect(Math.random()*200, Math.random()*60, 2, 2);
    }
  }

  async function loadCaptcha() {
    const res = await fetch('/api/captcha');
    const data = await res.json();
    drawCaptcha(data.code);
  }

  document.getElementById('btnRefreshCaptcha').addEventListener('click', loadCaptcha);
  canvas.addEventListener('click', loadCaptcha);

  form.addEventListener('submit', async (e) => {
    e.preventDefault();
    hideError();
    lockBox.classList.add('hidden');
    btnLogin.disabled = true;

    const payload = {
      login: document.getElementById('login').value.trim(),
      password: document.getElementById('password').value,
    };
    if (needCaptcha) {
      payload.captcha = captchaInput.value.trim();
    }

    try {
      const res = await fetch('/api/login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
      const data = await res.json();

      if (res.ok) {
        window.location.href = '/products';
        return;
      }

      if (data.need_captcha) {
        needCaptcha = true;
        captchaBlock.classList.remove('hidden');
        await loadCaptcha();
        captchaInput.value = '';
      }
      if (data.locked) {
        lockBox.textContent = data.error;
        lockBox.classList.remove('hidden');
        btnLogin.disabled = true;
        let left = 10;
        const t = setInterval(() => {
          left--;
          lockBox.textContent = `Вход заблокирован. Подождите ${left} сек.`;
          if (left <= 0) {
            clearInterval(t);
            lockBox.classList.add('hidden');
            btnLogin.disabled = false;
          }
        }, 1000);
      } else {
        showError(data.error || 'Ошибка входа');
        btnLogin.disabled = false;
      }
    } catch (err) {
      showError('Ошибка сети');
      btnLogin.disabled = false;
    }
  });

  document.getElementById('btnGuest').addEventListener('click', async () => {
    await fetch('/api/guest', { method: 'POST' });
    window.location.href = '/products';
  });
})();
