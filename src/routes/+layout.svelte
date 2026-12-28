<script lang="ts">
    import "../app.css";
    import Header from "#lib/Header.svelte";
    import { onNavigate } from "$app/navigation";

    let { children } = $props();

    onNavigate(({ shallow, type }) => {
        if (shallow && type === "goto") {
            return;
        }

        if (!document.startViewTransition) {
            return;
        }
        return new Promise((resolve) => {
            document.startViewTransition(() => resolve());
        });
    });
</script>

<div class="flex min-h-dvh flex-col font-sans">
    <Header />

    <div
        class="bg-bglight-1 dark:bg-bgdark-1 darkModeFade flex flex-1 flex-col text-gray-600 dark:text-gray-300"
        id="mainRoot"
    >
        <main class="flex flex-1 flex-col">
            {@render children()}
        </main>
    </div>
</div>
