<script lang="ts">
    import Meta from "#lib/Meta.svelte";
    import { resolve } from "$app/paths";

    let { data } = $props();

    let Post = $derived(data.component);
    let { title, description, date } = $derived(data.metadata);
</script>

<Meta {title} {description} {date} type="article" />

<div class="mx-auto w-full max-w-5xl pt-5 pb-20">
    <a
        href={resolve("posts")}
        class="text-linklight dark:text-linkdark px-10 text-lg font-semibold underline"
        aria-label="Back to Posts"
    >
        &larr; Back
    </a>

    <article class="prose dark:prose-invert mx-auto w-full max-w-5xl px-5 pt-10">
        <h1 class="text-center">{title}</h1>
        <h2 class="pb-10 text-center">{description}</h2>

        <Post />
    </article>
</div>
