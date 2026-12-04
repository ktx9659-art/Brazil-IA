# Brazil IA — versão 2 (app + backend)

## O que esta versão inclui
- Aplicativo Flutter Android com visual Brazil IA.
- Envio de mensagens para um backend HTTP.
- Indicador de carregamento e mensagens de erro.
- Histórico local de conversa.
- Backend Node.js que chama a Gemini API sem expor a chave dentro do APK.
- Limite básico de requisições por IP no backend.

**Ainda não é um APK pronto.** O projeto precisa que você configure a chave da API, hospede o backend e compile o app com Flutter. A cota gratuita depende do modelo, região, conta e limites vigentes do provedor; não é ilimitada.

## 1. Criar chave de IA
Use o Google AI Studio: https://aistudio.google.com/app/apikey
Confira os limites e condições da modalidade gratuita: https://ai.google.dev/gemini-api/docs/pricing

Não compartilhe sua chave e não a coloque no aplicativo Flutter.

## 2. Preparar o backend
É necessário Node.js 20 ou superior.
1. Entre na pasta `backend`.
2. Instale dependências: `npm install`
3. Copie `.env.example` para `.env`.
4. Coloque sua chave em `GEMINI_API_KEY` no `.env`.
5. Inicie com `npm start`.

Para produção, hospede o backend em um serviço HTTPS. Não publique o arquivo `.env` nem o envie junto com o APK.

## 3. Ligar o app ao backend
Abra `lib/main.dart` e altere:
`const String apiBaseUrl = 'https://YOUR-BACKEND-URL';`
para a URL HTTPS real do backend, sem barra no final.

Para teste no emulador Android, use `http://10.0.2.2:3000`, mas a configuração de produção deve usar HTTPS. Em um celular físico, use o endereço IP local do computador na mesma rede apenas para testes.

## 4. Gerar o APK no Windows
Instale Flutter SDK e Android Studio:
- https://docs.flutter.dev/get-started/install/windows
- https://developer.android.com/studio

Na pasta raiz do projeto:
```bash
flutter create .
flutter pub get
flutter build apk --release
```
O APK ficará em:
`build/app/outputs/flutter-apk/app-release.apk`

## 5. Testar no celular
Ative as Opções do desenvolvedor e a Depuração USB, conecte o aparelho ao PC e rode `flutter run`. Para instalar o APK final, transfira `app-release.apk` para o telefone e abra o arquivo.

## Segurança e privacidade
- A chave da API fica somente no backend.
- Configure limites de uso e monitore consumo no painel do provedor.
- Antes de distribuir publicamente, adicione autenticação, proteção contra abuso, política de privacidade e controles de custo.
- A cota gratuita pode mudar e pode ter limites diários/minutários; quando excedida, a IA pode parar temporariamente de responder.
