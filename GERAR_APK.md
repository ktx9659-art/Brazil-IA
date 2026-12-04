# Brazil IA — pacote pronto para gerar APK

Este pacote contém o código Flutter e uma automação do GitHub Actions para compilar o APK na nuvem.

## Gerar APK sem instalar Flutter no celular

1. Baixe e extraia este ZIP.
2. Entre em https://github.com e crie uma conta ou entre na sua conta.
3. Crie um repositório novo chamado `Brazil-IA`.
4. Envie todos os arquivos e pastas deste projeto para o repositório (incluindo a pasta oculta `.github`).
5. Abra a aba **Actions** do repositório.
6. Se aparecer a opção, permita executar workflows.
7. Execute **Build Brazil IA APK** em **Run workflow** (ou envie um commit para `main` para iniciar automaticamente).
8. Aguarde o processo terminar com status verde.
9. Abra a execução concluída e baixe o artefato **Brazil-IA-APK**.
10. Extraia o ZIP do artefato e instale `app-release.apk` no Android.

## Importante
- Não renomeie o ZIP do projeto para `.apk`. O APK precisa ser compilado.
- O APK gerado por esse fluxo instala e abre a interface da Brazil IA.
- Para respostas reais de IA, ainda é necessário configurar e hospedar o backend e colocar sua URL HTTPS em `lib/main.dart`. A chave da API deve ficar no backend, nunca dentro do APK.
- O GitHub Actions pode exigir habilitar permissões de Actions no repositório.
