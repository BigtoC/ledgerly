import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
  site: 'https://ledgerlylab.com',
  integrations: [
    starlight({
      title: 'Ledgerly',
      description: 'Private, local-first expense tracking.',
      customCss: ['./src/styles/custom.css'],
      sidebar: [
        { label: 'Home', link: '/' },
        {
          label: 'Ledgerly Guide',
          items: [
            { slug: 'ledgerly-guide/getting-started' },
            { slug: 'ledgerly-guide/main-screens' },
            { slug: 'ledgerly-guide/daily-usage' },
            { slug: 'ledgerly-guide/mvp-limitations' }
          ]
        },
        { slug: 'privacy' }
      ],
      social: [
        {
          icon: 'github',
          label: 'GitHub',
          href: 'https://github.com/BigtoC/ledgerly',
        },
      ],
    })
  ]
});
