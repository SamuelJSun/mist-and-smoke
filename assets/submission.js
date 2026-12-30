// 文字与邮箱由 site.json 生成。复制失败时选中地址，仍可手动复制。
(() => {
  const button = document.getElementById('copy-email');
  const email = document.getElementById('email');
  if (!button || !email) return;
  let reset;
  button.hidden = false;
  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(email.textContent);
      button.textContent = '已复制';
    } catch {
      const selection = window.getSelection();
      if (selection) selection.selectAllChildren(email);
      button.textContent = '请手动复制';
    }
    clearTimeout(reset);
    reset = setTimeout(() => {button.textContent = '复制邮箱'}, 2600);
  });
})();
