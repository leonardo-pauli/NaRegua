export interface DesktopBridge {
  isElectron: boolean;
  getVersion: () => Promise<string>;
  notify: (title: string, body: string) => Promise<boolean>;
  openExternal: (url: string) => Promise<boolean>;
}

declare global {
  interface Window {
    naReguaDesktop?: DesktopBridge;
  }
}

export function isElectronRuntime(): boolean {
  return Boolean(window.naReguaDesktop?.isElectron);
}

export async function sendDesktopNotification(
  title: string,
  body: string
): Promise<void> {
  try {
    if (window.naReguaDesktop?.notify) {
      await window.naReguaDesktop.notify(title, body);
      return;
    }
    if ("Notification" in window && Notification.permission === "granted") {
      new Notification(title, { body });
    }
  } catch {
    // Best effort OS notification
  }
}

export async function openExternalUrl(url: string): Promise<void> {
  if (window.naReguaDesktop?.openExternal) {
    await window.naReguaDesktop.openExternal(url);
    return;
  }
  window.open(url, "_blank", "noopener,noreferrer");
}
