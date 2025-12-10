# Guia Rápido de Setup - Sistema de Autenticação

## Pré-requisitos

- Ruby 3.2.2
- Node.js > 18
- Yarn
- PostgreSQL
- Conta Google para OAuth

## 1. Configuração Inicial

### Backend

```bash
# Instalar dependências Ruby
bundle install

# Configurar variáveis de ambiente
cp .env.example .env

# Editar .env com suas configurações
# Principalmente GOOGLE_CLIENT_ID e GOOGLE_CLIENT_SECRET
```

### Frontend

```bash
# Instalar dependências Node.js
yarn install

# Configurar SwitchUI (se necessário)
npm login --registry=https://npm.pkg.github.com --scope=@switchdreams
```

## 2. Configuração do Google OAuth

### No Google Cloud Console:

1. Acesse [Google Cloud Console](https://console.cloud.google.com/)
2. Crie um novo projeto ou selecione existente
3. Vá para "APIs & Services" > "Credentials"
4. Clique "Create Credentials" > "OAuth 2.0 Client IDs"
5. Configure:
   - **Application type**: Web application
   - **Name**: Scalador Authentication
   - **Authorized redirect URIs**:
     - Desenvolvimento: `http://localhost:3000/auth/google_oauth2/callback`
     - Produção: `https://seu-dominio.com/auth/google_oauth2/callback`

### Copie as credenciais para seu .env:

```bash
GOOGLE_CLIENT_ID=sua_client_id_aqui
GOOGLE_CLIENT_SECRET=sua_client_secret_aqui
```

## 3. Configuração do Banco de Dados

```bash
# Criar banco de dados
rails db:create

# Executar migrações
rails db:migrate

# (Opcional) Popular com dados de teste
rails db:seed
```

## 4. Iniciar Servidores

### Backend Rails

```bash
# Iniciar servidor Rails (porta 3000)
rails server

# Ou usando o script de desenvolvimento
./bin/dev
```

### Frontend React

```bash
# Se tiver frontend separado
cd frontend
yarn start

# Se estiver usando webpack dentro do Rails
./bin/webpack-dev-server
```

## 5. Testar Autenticação

1. Acesse `http://localhost:3000`
2. Clique em "Login com Google"
3. Faça login com sua conta Google
4. Verifique se você é redirecionado de volta autenticado

## 6. Testar API

```bash
# Testar endpoint de usuário atual
curl -H "Authorization: Bearer <seu_jwt_token>" \
     http://localhost:3000/api/v1/auth/current

# Testar logout
curl -X POST \
     -H "Authorization: Bearer <seu_jwt_token>" \
     http://localhost:3000/api/v1/auth/logout
```

## 7. Executar Testes

```bash
# Testes do backend
rails test

# Testes específicos de autenticação
rails test test/models/user_test.rb
rails test test/controllers/sessions_controller_test.rb
rails test test/integration/authentication_test.rb

# Testes do frontend (se configurado)
npm test
```

## 8. Verificação de Segurança

Após setup, verifique:

- [ ] Cookies estão marcados como Secure e HttpOnly em produção
- [ ] CORS está configurado corretamente para seu domínio
- [ ] Rate limiting está funcionando
- [ ] Tokens JWT têm expiração adequada
- [ ] Logs de autenticação estão sendo gerados

## Problemas Comuns

### "redirect_uri_mismatch"
- Verifique se a URL no Google Console corresponde exatamente à sua aplicação
- Inclua protocolo, domínio e porta se necessário

### "Invalid client"
- Verifique se GOOGLE_CLIENT_ID está correto no .env
- Confirme que o app OAuth está ativo no Google Console

### Erros de banco de dados
- Verifique se PostgreSQL está rodando
- Confirme credenciais do banco no .env
- Execute `rails db:reset` para recriar tudo

## Comandos Úteis

```bash
# Resetar banco de dados
rails db:reset

# Verificar rotas de autenticação
rails routes | grep auth

# Abrir console Rails
rails console

# Verificar logs
tail -f log/development.log

# Limpar logs
rails log:clear
```

## Próximos Passos

1. **Integração com Frontend**: Integre os componentes React com sua aplicação
2. **Deploy**: Configure variáveis de ambiente para produção
3. **Monitoramento**: Configure logs e alertas para segurança
4. **Testes Adicionais**: Adicione testes para seus casos de uso específicos

## Suporte

Para dúvidas ou problemas:

1. Verifique os logs em `log/development.log`
2. Consulte a documentação completa em `docs/authentication.md`
3. Verifique os testes existentes para exemplos de uso