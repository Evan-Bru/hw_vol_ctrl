# 🔊 HW Vol Ctrl

Um controle de volume vertical inspirado nos medidores "gel" de consoles clássicos: blocos vitrificados empilhados em formato de cunha, que acendem de baixo para cima conforme o volume sobe, referência do controle de volume usado pelo Shirako no filme hotwheels no desafio do Reino do Pântano. Fiz este projeto como um estudo de `CustomPainter` e gestos em Flutter.

> Projeto de estudo/portfólio. O foco é o widget de volume — o app em si é uma tela de demonstração.

## ✨ Destaques

- **Blocos "gel" desenhados à mão** com `CustomPainter`: gradiente, bojo 3D, gloss especular no topo e sombra na base.
- **Formato de cunha contínuo** — a largura decresce do topo para a base sem degraus, porque a base de um bloco usa o mesmo fator do topo do bloco de baixo.
- **Interação por arrasto e toque** na vertical, com o valor sempre preso entre o mínimo e o máximo.
- **Animação orgânica** — manchas internas oscilam suavemente para dar vida.
- **Widget configurável** (quantidade de blocos, alturas, larguras, faixa de valores).

## 🖼️ Referências de design

As imagens que usei como referência visual estão em [`../models_img`](../models_img).

## 🚀 Como rodar

Pré-requisitos: [Flutter](https://docs.flutter.dev/get-started/install) 3.x com
o canal stable.

```bash
flutter pub get
flutter run          # escolha o dispositivo (Windows, Android, Web...)
```

Rodar os testes:

```bash
flutter test
```

## 🧩 Usando o widget

O `VolumeControl` recebe o valor atual e um callback de mudança — quem usa
decide onde guardar o estado:

```dart
double _volume = 65;

VolumeControl(
  volume: _volume,
  onVolumeChanged: (value) => setState(() => _volume = value),
  segmentCount: 10,   // quantos blocos empilhar
  min: 0,
  max: 100,
  maxWidth: 150,      // largura do bloco mais largo (topo)
  segmentHeight: 46,  // altura fixa de cada bloco
  minWidthFactor: 0.70, // largura do bloco mais estreito (base)
);
```

## 📁 Estrutura

```
lib/
├── main.dart                         # raiz do app + tela de demonstração
└── widgets/
    └── volume_control/
        ├── volume_control.dart       # empilha os blocos e trata os gestos
        ├── volume_readout.dart       # disponibiliza a leitura de volume para uso externo
        └── volume_segment.dart       # desenha um bloco "gel" (painters/clipper)
test/
├── app_test.dart                     # o app sobe e mostra o controle
└── widgets/
    ├── volume_control_test.dart      # blocos acesos, faixa de valores, toques
    └── volume_segment_test.dart      # o bloco renderiza nos dois estados
```

## 🛠️ Tecnologias

- [Flutter](https://flutter.dev/) (Material)
- `CustomPainter` / `CustomClipper` para o desenho dos blocos
- `flutter_lints` para o padrão de análise estática

## 📄 Licença

Projeto pessoal de estudo. Sinta-se à vontade para usar como referência.
