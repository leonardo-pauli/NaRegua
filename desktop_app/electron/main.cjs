const { app, BrowserWindow, ipcMain, Notification, shell } = require("electron");
const path = require("path");

const isDev = Boolean(process.env.ELECTRON_START_URL);
let mainWindow = null;

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1380,
    height: 860,
    minWidth: 1024,
    minHeight: 680,
    title: "Na Régua Pro — Painel do Barbeiro",
    icon: path.join(__dirname, "..", "build", "icon.png"),
    backgroundColor: "#161028",
    autoHideMenuBar: true,
    show: false,
    webPreferences: {
      preload: path.join(__dirname, "preload.cjs"),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  });

  mainWindow.once("ready-to-show", () => {
    mainWindow?.show();
  });

  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith("https://") || url.startsWith("http://")) {
      shell.openExternal(url);
    }
    return { action: "deny" };
  });

  if (isDev) {
    mainWindow.loadURL(process.env.ELECTRON_START_URL);
  } else {
    mainWindow.loadFile(path.join(__dirname, "..", "dist", "index.html"));
  }

  mainWindow.on("closed", () => {
    mainWindow = null;
  });
}

app.whenReady().then(() => {
  app.setAppUserModelId("com.naregua.barber.desktop");

  ipcMain.handle("app:version", () => app.getVersion());

  ipcMain.handle("app:notify", (_event, payload) => {
    if (!Notification.isSupported()) return false;
    const title = typeof payload?.title === "string" ? payload.title : "Na Régua Pro";
    const body = typeof payload?.body === "string" ? payload.body : "";
    const notification = new Notification({ title, body });
    notification.on("click", () => {
      if (mainWindow) {
        if (mainWindow.isMinimized()) mainWindow.restore();
        mainWindow.focus();
      }
    });
    notification.show();
    return true;
  });

  ipcMain.handle("app:openExternal", async (_event, url) => {
    if (
      typeof url === "string" &&
      (url.startsWith("https://") || url.startsWith("mailto:") || url.startsWith("tel:"))
    ) {
      await shell.openExternal(url);
      return true;
    }
    return false;
  });

  createWindow();

  app.on("activate", () => {
    if (BrowserWindow.getAllWindows().length === 0) {
      createWindow();
    }
  });
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") {
    app.quit();
  }
});
