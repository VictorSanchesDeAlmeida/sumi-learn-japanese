# Sumi: O Caminho do Kana

RPG de batalhas para aprender **hiragana e katakana**, feito em **Godot 4.8** e pensado para quem fala português do Brasil. Um dragão engoliu a tinta do mundo, e um aprendiz de calígrafo recupera os kana enfrentando criaturas do folclore japonês.

![Tela de título](docs/titulo.png)

## Como se joga

| Batalha | Golpe de palavra |
|---|---|
| ![Batalha](docs/batalha.png) | ![Golpe de palavra](docs/golpe-de-palavra.png) |
| No ataque, você vê o kana e escolhe o som. Na defesa, o contrário. | A tinta acumulada vira uma palavra real, escrita kana por kana. |

| Estudo | Caminho sem fim |
|---|---|
| ![Estudo](docs/estudo.png) | ![Mapa](docs/caminho-sem-fim.png) |
| Ordem dos traços animada e dicas de pronúncia para brasileiros. | Depois do dragão, as fases são geradas sem limite. |

O mundo do katakana troca a tinta sobre papel por ouro sobre índigo:

![Dragão no mundo katakana](docs/dragao-katakana.png)

O layout se adapta à tela em pé, já pensando na versão para celular:

![Telas em formato de celular](docs/celular.png)

## Destaques técnicos

- **Revisão adaptativa:** cada kana tem um nível de domínio. Os mais fracos aparecem mais, e um erro volta duas ou três perguntas depois.
- **Fases infinitas e determinísticas:** o número da fase é a semente, então a mesma fase é sempre igual. A dificuldade acompanha o nível esperado do jogador.
- **Mapa reciclado:** um conjunto fixo de botões cobre qualquer quantidade de fases.
- **Regras separadas da tela:** `scripts/batalha.gd` não conhece a interface, o que permite simular centenas de batalhas nos testes.
- **Uma arte, duas paletas:** as imagens guardam tinta, destaque e opacidade nos canais de cor, e um shader aplica a paleta de cada mundo.
- **Arte e som por código:** as pinceladas, os efeitos e a música são gerados em Python (`ferramentas/`).

## Como rodar

1. Instale o [Godot 4.8](https://godotengine.org/download) (versão padrão, sem .NET).
2. Baixe ou clone este repositório.
3. No Godot, escolha **Importar**, selecione o `project.godot` e aperte **F5**.

| Tecla | Ação |
|---|---|
| 1 a 4 | Responder |
| Q | Golpe de palavra |
| E | Tomar chá (cura) |
| Espaço | Continuar |
| Esc | Voltar |
| F11 | Tela cheia |

Tudo também funciona com mouse ou toque.

## Testes

Conferem todo o conteúdo e simulam batalhas com jogadores de 60%, 80% e 95% de acerto, inclusive em 500 fases do caminho sem fim:

```
godot --headless --path . --import
godot --headless --path . res://testes/regras.tscn
```

## Organização

```
scripts/      conteúdo, regras, progresso, som e interface
telas/        uma tela por arquivo
testes/       validação e simulação
arte/ audio/  imagens e sons usados no jogo
dados/        ordem dos traços
ferramentas/  scripts Python que geram arte, sons e traços
```

## Próximos passos

- [ ] Sons combinados (きゃ, しゅ), っ e ー
- [ ] Treino de escrita com o dedo
- [ ] Versão para Android
- [ ] Primeiros kanji

## Créditos

- Ordem dos traços: [KanjiVG](https://kanjivg.tagaini.net), de Ulrich Apel, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). O arquivo `dados/tracos.json` é derivado dele e segue a mesma licença.
- Fontes Klee One e Yuji Boku: SIL Open Font License 1.1.

Detalhes em [LICENCAS.txt](LICENCAS.txt).
