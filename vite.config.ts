import adapter from "@sveltejs/adapter-static";
import { sveltekit } from "@sveltejs/kit/vite";
import { mdsvex } from "mdsvex";
import { createHighlighter } from "shiki";
import tailwindcss from "@tailwindcss/vite";
import { enhancedImages } from "@sveltejs/enhanced-img";
import { defineConfig } from "vite";
import Icons from "unplugin-icons/vite";

const highlightThemeLight = "github-light";
const highlightThemeDark = "github-dark";

const highlighter = await createHighlighter({
    themes: [highlightThemeLight, highlightThemeDark],
    langs: ["javascript", "typescript", "cpp", "python"]
});

export default defineConfig({
    plugins: [
        tailwindcss(),
        enhancedImages(),

        mdsvex({
            extensions: [".md", ".svx"],
            heading_ids: true,
            math: {
                renderer: "katex"
            },
            highlight: (code, { lang, inline }) => {
                if (inline || !highlighter.getLoadedLanguages().includes(lang)) {
                    return null;
                }
                return highlighter.codeToHtml(code, {
                    lang,
                    themes: {
                        light: highlightThemeLight,
                        dark: highlightThemeDark
                    },
                    defaultColor: false
                });
            }
        }),

        sveltekit({
            adapter: adapter()
        }),

        Icons({ compiler: "svelte" })
    ],

    server: {
        host: "0.0.0.0",
        port: 5173
    }
});
