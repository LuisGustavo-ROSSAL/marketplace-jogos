# Marketplace API — NestJS + Prisma

API REST organizada por módulos NestJS, usando o modelo de dados de `Usuario`, `Colecao`, `Venda` e `AvaliacaoComprador`.

## Requisitos

- Node.js 20.19+ (recomendado para Prisma 7)
- npm

## Configuração

```bash
cd backend
npm install
```

Crie `backend/.env` com a configuração SQLite e um segredo JWT próprio:

```env
DATABASE_URL="file:./dev.db"
PORT=3001
JWT_SECRET="substitua-por-um-segredo-aleatorio"
```

Gere o Prisma Client e aplique as migrações existentes ao banco:

```bash
npx prisma generate
npx prisma migrate deploy
npm run start:dev
```

Se a migração falhar com o caminho relativo do SQLite no Windows, use um caminho absoluto em `DATABASE_URL`, por exemplo `file:C:/caminho/marketplace-jogos/backend/dev.db`.

A API usa `http://localhost:3001/api` por padrão. Ajuste `PORT` para usar outra porta.

> Este projeto mantém SQLite por ser o banco usado no ZIP de referência. Para usar PostgreSQL ou MySQL, é necessário alterar o provider, a URL e o adaptador do Prisma.

## Rotas

Todas as rotas usam o prefixo `/api`. Login, cadastro e leitura das coleções são públicos. As demais rotas exigem o cabeçalho `Authorization: Bearer <access_token>`.

| Método | Rota | Descrição |
|---|---|---|
| POST | `/auth/login` | Entrar com `email` e `password` |
| POST | `/auth/register` | Cadastrar com `name`, `email` e `passwordHash` |
| POST | `/usuarios` | Criar usuário como administrador com `nome`, `email` e `senha` |
| GET | `/usuarios` | Listar usuários como administrador |
| GET | `/usuarios/:id` | Consultar a própria conta ou acessar como administrador. Retorna `id`, `nome`, `email` e `role` |
| PATCH | `/usuarios/:id` | Atualizar `nome` e/ou `email` da própria conta ou como administrador. Retorna a conta atualizada |
| DELETE | `/usuarios/:id` | Excluir usuário como administrador |
| POST | `/colecoes` | Criar anúncio com `nomeConsole` e, opcionalmente, `preco`, `condicao`, `ano`, `descricao` e `imagemUrl`. O vendedor vem do token |
| GET | `/colecoes` | Listar anúncios, transações e nome do vendedor |
| GET | `/colecoes/:id` | Consultar um anúncio, suas transações e o nome do vendedor |
| PATCH | `/colecoes/:id` | Atualizar os campos do anúncio |
| DELETE | `/colecoes/:id` | Excluir coleção |
| POST | `/vendas` | Criar venda (`{ "idColecao": 1, "idVendedor": 1, "idComprador": null }`) |
| GET | `/vendas` | Listar vendas com relações |
| GET | `/vendas/:id` | Buscar venda |
| PATCH | `/vendas/:id` | Atualizar coleção, vendedor ou comprador |
| DELETE | `/vendas/:id` | Excluir venda |
| POST | `/avaliacoes` | Criar avaliação (`{ "idVenda": 1, "idUsuario": 2, "idVendor": 1 }`) |
| GET | `/avaliacoes` | Listar avaliações |
| GET | `/avaliacoes/:id` | Buscar avaliação |
| DELETE | `/avaliacoes/:id` | Excluir avaliação |

## Autenticação e Flutter

As duas rotas de autenticação retornam HTTP 201 com `access_token` e `user` (`sub`, `email`, `name` e `role`). No cadastro, `passwordHash` recebe a senha e o backend gera o hash com bcrypt. No login, o NestJS consulta o usuário via Prisma e retorna HTTP 401 para credenciais inválidas.

O JWT expira em um dia. O Flutter guarda o token em armazenamento seguro e valida a sessão salva consultando o perfil com Bearer. Sair apaga a sessão no dispositivo.

O Flutter usa `http://10.0.2.2:3001/api` no emulador Android e `http://localhost:3001/api` nas outras plataformas. Para outra porta, host ou dispositivo físico, passe `--dart-define=API_BASE_URL=<url-com-prefixo-api>`. Em produção, use uma URL HTTPS.

## Exemplo de fluxo

1. Cadastre um vendedor em `POST /api/auth/register` e guarde o token.
2. Cadastre um comprador em `POST /api/auth/register`.
3. Com o token do vendedor, publique um anúncio em `POST /api/colecoes`.
4. Crie uma venda em `POST /api/vendas`, passando os IDs existentes.
5. Registre uma avaliação em `POST /api/avaliacoes`.

O banco garante as referências pelas relações do Prisma. As rotas de criação retornam o registro criado e, quando aplicável, seus dados relacionados.
