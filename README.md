# Scalador

Plataforma de freelancer para o mercado de food service

## Requisitos

- Ruby 3.2.2
- NodeJs > 18
- Yarn

## Quick Start

- Configurar SwitchUI (Ver seção abaixo)
- `bundle install`
- `yarn install`
- Configure as variáveis de ambiente
- `rails db:setup`
- `./bin/dev`

## Biblioteca de Componentes (SwitchUI)

Para biblioteca de componentes utilizamos a SwitchUI que é uma biblioteca interna da
SwitchDreams: https://ui.switchdreams.com.br/

Ela é um pacote privado e para ter acesso é necessário fazer o login no github registry e ter o acesso ao repositório

(No lugar do password use um TOKEN)

```bash
npm login --registry=https://npm.pkg.github.com --scope=@switchdreams
```

## Configurações de variáveis de ambiente

Crie um arquivo chamado config/application.yml no seguinte formato:

```yaml
# Necessárias para ambiente local
DB_USER: ''
DB_PASSWORD: ''

# Não necessárias para ambiente local
SENDGRID_API_KEY: ''
SENDGRID_SENDER_EMAIL: ''

GOOGLE_MAPS_API_KEY: ''

GOOGLE_CLIENT_SECRET: ''
GOOGLE_CLIENT_ID: ''

PAYMENT_API_KEY: ''
PAYMENT_API_URL: "https://sandbox.asaas.com/api"
PAYMENT_API_AUTH_TOKEN: ''
```

## Como fazer o deploy?

O deploy é realizado atualmente na DigitalOcean com kubernetes via ferramenta argocd, é uma stack complexa e robusta,
mas, na prática para fazer as atualizações é necessário somente rodar a action de Deploy Production no github

## Serviços Utilizados

- Sendgrid: E-mails
- Google Maps: Geolocalização
- Google OAuth: Autenticação
- Asaas: Pagamentos
- Digital Ocean: Hospedagem

## Como configurar o Asaas

No ASAAS precisamos habilitar os webhooks e configurar api key para o desenvolvimento

- Nos webhooks habilite os webhooks de transações
- Nos webhooks configure a url `http://URL/webhooks/transactions`
- Nos webhooks configure a secret batendo com a configuração da secret em crendentials
- Na aba de api key gere uma nova api key e configure a variável de ambiente `PAYMENT_API_KEY` com o valor da api key ou
  em crendentials para ambientes de produção

### OBS:

- O Cloudflare bloquea as requisições que contem o cabeçalho `User-Agent` com o valor `Java`, que são enviadas pelo
  ASAAS, então é imporante desabilitar a config no cloudflare

## Diagrama do Banco de dados

https://dbdiagram.io/d/Scalador-6537ad6dffbf5169f056ffdb (Desatualizado, melhor ver o schema)

## Recursos

- [Vídeo para Onboarding dos devs](https://drive.google.com/file/d/1H629JTWFKBabMEXa2MDgBg39Vs7Dv0P2/view?usp=drive_link)
- [Vídeos explicativos da plataforma](https://drive.google.com/drive/folders/1W3Zi94u06XEZcg8wbrnL_yaVvGEdUdc4?usp=sharing)
- [Figma](https://www.figma.com/design/nQgaOPbNu9pARM5Oo03wyF/Scalador---Website?node-id=901-3913&t=gbdIwiakfAh90098-1)