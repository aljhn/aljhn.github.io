import adapter from "@sveltejs/adapter-static";
import { vitePreprocess } from "@sveltejs/vite-plugin-svelte";
import { mdsvex } from "mdsvex";
import remarkMath from "remark-math";
import rehypeKatexSvelte from "rehype-katex-svelte";
import rehypeSlug from "rehype-slug";
import { createHighlighter } from "shiki";
import tailwindcss from "@tailwindcss/vite";
import { sveltekit } from "@sveltejs/kit/vite";
import { enhancedImages } from "@sveltejs/enhanced-img";
import { defineConfig } from "vite";
import Icons from "unplugin-icons/vite";

const hightlightThemeLight = "github-light";
const hightlightThemeDark = "github-dark";

const highlighter = await createHighlighter({
    themes: [hightlightThemeLight, hightlightThemeDark],
    langs: ["javascript", "typescript", "cpp", "python"]
});

const mdsvexConfig = mdsvex({
    extensions: [".md", ".svx"],
    smartypants: false,
    remarkPlugins: [remarkMath],
    rehypePlugins: [rehypeSlug, rehypeKatexSvelte],
    highlight: {
        highlighter: (code, lang = "text") => {
            return highlighter.codeToHtml(code, {
                lang,
                themes: { light: hightlightThemeLight, dark: hightlightThemeDark },
                defaultColor: false
            });
        }
    }
});

export default defineConfig({
    plugins: [
        tailwindcss(),
        enhancedImages(),
        sveltekit({
            extensions: [".svelte", ".md", ".svx"],
            preprocess: [mdsvexConfig, vitePreprocess()],
            adapter: adapter()
        }),
        Icons({ compiler: "svelte" })
    ],
    server: { host: "0.0.0.0", port: 5173 }
});
