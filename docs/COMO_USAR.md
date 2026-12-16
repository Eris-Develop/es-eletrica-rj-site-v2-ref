# Como usar

1. Configure Supabase.
2. Rode `schema.sql` e, em seguida, os scripts `v2_4` até `v2_8` em ordem, conforme o README.
3. Crie `.env.local`.
4. Crie o usuário no Supabase Auth e adicione seu UUID à tabela `admin_users`.
5. Instale dependências.
6. Rode local.
7. Faça build.
8. Envie `out/` para Netlify Drop.

Este projeto não depende de GitHub para publicar, mas pode ser enviado ao GitHub normalmente sem `node_modules`.
O deploy estático não inclui rotas `app/api`; integrações server-side precisam ser publicadas como funções Netlify ou em um servidor Next.js.
