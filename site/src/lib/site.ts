import { createSiteHelpers, secondaryButton } from "@handcut/site-kit/lib/site";

export const { asset, page } = createSiteHelpers(import.meta.env.BASE_URL);
export const repo = "https://github.com/handcut-sh/shinku";
export const secondary = secondaryButton;
