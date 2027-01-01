# Bichodex (nome provisório)

"Pokédex da vida real": você fotografa um bicho, planta ou flor real; o app
transforma a foto em **pixel art**, guarda a **mídia original** e tudo entra na
sua **coleção pessoal**.

> Nome `bichodex` e o bundle id `app.bichodex` são **provisórios** — identidade
> é uma decisão de fase posterior. Trocar depois exige renomear o pacote.

## Status — Etapa 0 (fatia vertical)

Loop implementado, **100% local** (sem conta, sem backend, sem nuvem):

1. Coleção (grade de pixel art) → botão **Capturar**.
2. Aviso claro sobre o uso da câmera → abre a câmera (só em primeiro plano).
3. Foto → **pixelização no aparelho** → salva pixel art + original.
4. Detalhe: alterna pixel art / original e remove da coleção.

## Como rodar

Pré-requisitos: Flutter 3.47+, Android SDK (via Android Studio), celular Android
com Depuração USB ligada (ou um emulador).

```bash
flutter pub get
flutter devices      # confirmar o aparelho conectado
flutter run
```

## Estrutura

| Arquivo | Papel |
|---|---|
| `lib/main.dart` | Entrada do app + tema |
| `lib/screens/collection_screen.dart` | Coleção em grade + início da captura |
| `lib/screens/capture_screen.dart` | Câmera → captura → salvar |
| `lib/screens/detail_screen.dart` | Pixel art × original + remover |
| `lib/services/pixelizer.dart` | Algoritmo foto → pixel art (offline) |
| `lib/models/capture.dart` | Modelo + persistência local (JSON) |

## Decisões travadas

- **App:** Flutter · **Backend (fase posterior):** Supabase · **Loja:** Android primeiro
- **Pixel art:** algorítmica/offline (sem IA)
- **Identificação de espécie:** API externa (iNaturalist/Pl@ntNet/Vision) — entra na Etapa 1
- **Feed de descobertas:** só pessoal no MVP

## Privacidade e segurança (desde já)

- Câmera só em primeiro plano, com explicação antes do pedido.
- Mídias ficam no diretório privado do app; nada sai do aparelho na Etapa 0.
- **A fazer antes de compartilhar/feed:** remover EXIF (GPS) das fotos;
  ofuscar localização de espécies sensíveis; moderação de conteúdo; fluxo de
  acesso/exclusão de dados (LGPD). Pontos legais → revisão especializada.

## Próximas etapas

- **Etapa 1:** conta (login anônimo) + sync no Supabase + identificação de espécie por API.
- **Etapa 2:** POIs/mapa das descobertas, missões, feed (amigos/público) com moderação.
- **Etapa 3:** ferramentas administrativas e de denúncia.
