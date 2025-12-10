# Sistema de Autenticação Scalador

Este documento descreve o sistema de autenticação implementado na plataforma Scalador utilizando Google OAuth 2.0.

## Visão Geral

O sistema de autenticação foi projetado para proporcionar uma experiência de login segura e intuitiva, utilizando OAuth 2.0 com o Google como provedor principal. A arquitetura suporta múltiplos provedores OAuth e permite expansão futura para outros métodos de autenticação.

## Arquitetura

### Backend (Ruby on Rails)

- **OmniAuth**: Middleware para autenticação OAuth
- **Devise**: Framework de autenticação (opcional para recursos futuros)
- **JWT**: Tokens para autenticação de API
- **Session Management**: Sessões baseadas em cookies para web

### Frontend (React)

- **Context API**: Gerenciamento de estado de autenticação
- **React Router**: Proteção de rotas
- **Axios**: Comunicação com API backend

## Fluxo de Autenticação

### 1. Login

```
Usuário clica em "Login com Google"
→ Redirect para Google OAuth
→ Autenticação no Google
→ Callback para aplicação
→ Criação/atualização de usuário
→ Estabelecimento de sessão
```

### 2. Acesso à API

```
Request com JWT token
→ Validação do token
→ Autenticação do usuário
→ Retorno de dados protegidos
```

### 3. Logout

```
Usuário solicita logout
→ Invalidação de sessão
→ Limpeza de tokens
→ Redirect para página inicial
```

## Componentes Principais

### Models

#### User (`app/models/user.rb`)
- Armazena informações básicas do usuário
- Relacionamento com múltiplas identidades OAuth
- Métodos para gerenciamento de perfis OAuth

#### Identity (`app/models/identity.rb`)
- Armazena credenciais OAuth por provedor
- Gerenciamento de refresh tokens
- Validação de expiração de tokens

### Controllers

#### SessionsController (`app/controllers/sessions_controller.rb`)
- Gerenciamento de sessões web
- Handlers de login/logout
- Tratamento de erros de autenticação

#### OmniauthCallbacksController (`app/controllers/omniauth_callbacks_controller.rb`)
- Processamento de callbacks OAuth
- Criação/atualização de usuários
- Redirecionamento pós-autenticação

#### API::V1::AuthController (`app/controllers/api/v1/auth_controller.rb`)
- Endpoints RESTful para autenticação
- Validação de tokens JWT
- Dados do usuário atual

### Frontend Components

#### AuthContext (`app/frontend/contexts/AuthContext.jsx`)
- Gerenciamento global de estado de autenticação
- Métodos de login/logout
- Persistência de tokens

#### LoginButton (`app/frontend/components/auth/LoginButton.jsx`)
- Botão de login com design da SwitchUI
- Tratamento de estados de carregamento
- Exibição de erros

#### UserMenu (`app/frontend/components/auth/UserMenu.jsx`)
- Menu dropdown para usuário autenticado
- Informações do perfil
- Opções de logout e configurações

#### ProtectedRoute (`app/frontend/components/auth/ProtectedRoute.jsx`)
- Componente para proteção de rotas
- Verificação de autenticação
- Redirect automático

## Endpoints da API

### GET /api/v1/auth/current
Retorna informações do usuário autenticado.

**Headers:**
```
Authorization: Bearer <jwt_token>
```

**Response (200 OK):**
```json
{
  "success": true,
  "user": {
    "id": 1,
    "name": "João Silva",
    "email": "joao@example.com",
    "avatar_url": "https://lh3.googleusercontent.com/...",
    "has_google_oauth": true,
    "login_provider": "google_oauth2"
  },
  "auth_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9..."
}
```

**Response (401 Unauthorized):**
```json
{
  "success": false,
  "error": "Usuário não autenticado"
}
```

### POST /api/v1/auth/logout
Invalida a sessão atual do usuário.

**Headers:**
```
Authorization: Bearer <jwt_token>
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Logout realizado com sucesso"
}
```

## Configuração do Ambiente

### Variáveis de Ambiente

```yaml
# config/application.yml
GOOGLE_CLIENT_ID: "sua_google_client_id"
GOOGLE_CLIENT_SECRET: "sua_google_client_secret"
SESSION_SECRET: "sua_session_secret"
JWT_SECRET_KEY: "sua_jwt_secret_key"
FRONTEND_URL: "http://localhost:3000"
```

### Configuração do Google OAuth

1. Acesse o [Google Cloud Console](https://console.cloud.google.com/)
2. Crie um novo projeto ou selecione um existente
3. Ative a API Google+ e Google People
4. Crie credenciais OAuth 2.0
5. Configure URIs de redirecionamento:
   - Desenvolvimento: `http://localhost:3000/auth/google_oauth2/callback`
   - Produção: `https://seu-dominio.com/auth/google_oauth2/callback`

## Segurança

### CSRF Protection
- Tokens CSRF para requisições web
- Proteção por header para APIs
- Validação automática em controllers

### Rate Limiting
- Limite de 5 tentativas de login por minuto por IP
- Limite de 10 requisições de API por minuto
- Proteção contra ataques de força bruta

### Session Security
- Cookies secure em produção
- HttpOnly para sessões
- Configuração SameSite strict
- Expiração automática de sessões

### JWT Security
- Tokens com expiração de 24 horas
- Assinatura HS256
- Validação automática de expiração

## Testes

### Testes Unitários
- Modelos: `test/models/user_test.rb`
- Controllers: `test/controllers/sessions_controller_test.rb`
- Frontend: `test/frontend/auth.test.jsx`

### Testes de Integração
- Fluxo completo de OAuth: `test/integration/authentication_test.rb`
- API endpoints: inclusos nos testes de integração

### Executar Testes
```bash
# Backend
rails test

# Frontend (requer configuração adicional)
npm test
```

## Deploy

### Checklist de Deploy para Produção

1. **Configuração de Ambiente**
   - [ ] Configurar variáveis de ambiente no DigitalOcean
   - [ ] Atualizar URLs de callback OAuth
   - [ ] Configurar domínios CORS permitidos

2. **Segurança**
   - [ ] Gerar novos segredos para session e JWT
   - [ ] Configurar HTTPS
   - [ ] Verificar headers de segurança

3. **Banco de Dados**
   - [ ] Executar migrações
   - [ ] Verificar backup dos dados
   - [ ] Configurar connection pooling

4. **Monitoramento**
   - [ ] Configurar logs de autenticação
   - [ ] Monitorar taxas de erro
   - [ ] Alertas para falhas de login

## Troubleshooting

### Problemas Comuns

#### "redirect_uri_mismatch" no Google OAuth
- Verifique se a URI de redirecionamento no Google Console corresponde exatamente à URL da aplicação
- Inclua o protocolo (http/https) e porta se necessário

#### "CSRF token verification failed"
- Verifique se o frontend está enviando o header X-CSRF-Token
- Para APIs, utilize tokens JWT em vez de cookies de sessão

#### Tokens JWT expirados
- Implemente refresh de tokens no frontend
- Configure timeout automático para expiração de sessão

#### Sessões persistindo após logout
- Verifique se o método `sign_out` está sendo chamado corretamente
- Limpe cookies e localStorage no frontend

## Melhorias Futuras

1. **Multi-provider Authentication**
   - Facebook OAuth
   - GitHub OAuth
   - LinkedIn OAuth

2. **Email Verification**
   - Verificação obrigatória de email
   - Reenvio de email de verificação

3. **Two-Factor Authentication**
   - Autenticação por SMS
   - Apps de autenticação (TOTP)

4. **Social Profile Import**
   - Importação automática de perfil
   - Sincronização de avatar

5. **Session Analytics**
   - Monitoramento de sessões ativas
   - Detecção de atividades suspeitas

## Referências

- [OmniAuth Documentation](https://github.com/omniauth/omniauth)
- [Google OAuth 2.0 Documentation](https://developers.google.com/identity/protocols/oauth2)
- [Rails Authentication Guide](https://guides.rubyonrails.org/security.html)
- [React Authentication Best Practices](https://reactrouter.com/web/example/auth-workflow)