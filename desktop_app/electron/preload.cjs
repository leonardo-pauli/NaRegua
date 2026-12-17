const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("naReguaDesktop", {
  isElectron: true,
  getVersion: () => ipcRenderer.invoke("app:version"),
  notify: (title, body) => ipcRenderer.invoke("app:notify", { title, body }),
  openExternal: (url) => ipcRenderer.invoke("app:openExternal", url),
});
