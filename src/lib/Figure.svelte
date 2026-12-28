<script lang="ts">
    interface Figure {
        src: { img: { src: string; w: number; h: number }; sources: Record<string, string> };
        darksrc: { img: { src: string; w: number; h: number }; sources: Record<string, string> };
        alt: string;
        caption: string;
    }

    const { src, darksrc, alt, caption }: Figure = $props();
</script>

<figure class="my-5 flex flex-col items-center">
    <enhanced:img {src} {alt} class="block rounded-md shadow-lg dark:hidden" sizes="1200px" />
    <enhanced:img src={darksrc} {alt} class="hidden rounded-md shadow-lg dark:block" sizes="1200px" />
    <figcaption class="text-textlight-2 dark:text-textdark-2 darkModeFade mt-3 px-20 text-sm">{caption}</figcaption>
</figure>
