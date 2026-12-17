export const APP_LINKS = {
  /**
   * Preencha com os links oficiais assim que o app for publicado nas lojas.
   * Quando vazios, os botões abrem o modal informativo de download.
   */
  playStoreUrl: process.env.NEXT_PUBLIC_PLAY_STORE_URL ?? "",
  appStoreUrl: process.env.NEXT_PUBLIC_APP_STORE_URL ?? "",
} as const;
