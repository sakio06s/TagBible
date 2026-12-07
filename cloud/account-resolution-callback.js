/* Do not consume old secondary OAuth callbacks or resume deletion. */
try{for(const key of Object.keys(sessionStorage))if(key==='tagbible.resolution.flow'||key.startsWith('tagbible.resolution.auth'))sessionStorage.removeItem(key)}catch(_){}
document.getElementById('resolutionCallbackStatus').textContent='帳號綁定功能已停用，請返回 TagBible，以 Google 或 LINE 分別登入。原有帳號資料不會因開啟此頁而變更。';
history.replaceState(null,'','/account-resolution/');
