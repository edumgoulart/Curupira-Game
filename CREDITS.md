# Créditos

**Curupira: O Protetor da Floresta**

A tela de créditos do jogo mostra só uma versão curta (equipe, agradecimentos e a licença do
Godot), a partir de `game/dados/creditos.tres`. Este arquivo guarda o detalhe de cada asset.

## Equipe

| Nome | Foco |
| --- | --- |
| Arthur Campello Gausmann | Programação e negócios |
| Eduardo Maliszewski Goulart | Programação e arte |

## Assets

Nenhum asset do jogo é de terceiros: não há licença de terceiros a cumprir além da do Godot
(abaixo).

| O quê | Onde fica | Como foi feito | Autoria |
| --- | --- | --- | --- |
| Pixel art (personagens, chefes, arenas, mapa, HUD, menus, abertura, ícones dos botões) | `game/assets/pixel/` | Desenhada em código pelo gerador `art/pixel/gerador/` (JavaScript), com retoques no Krita | Equipe |
| Fontes em pixel (`fonte_pixel`, `fonte_texto`) | `game/assets/pixel/ui/` | Desenhadas no mesmo gerador (`menu_px.js`) | Equipe |
| Folhas do dash | `game/assets/efeitos/folha.png` | Arte antiga, de antes do gerador | Equipe (confirmar) |
| Música (8 faixas) e efeitos sonoros (56) | `game/assets/audio/` | Compostos e sintetizados em código pelo gerador `art/audio/gerador/` (Python, sem samples nem bibliotecas de terceiros) | Equipe |

## Ferramentas

- [Godot Engine](https://godotengine.org) 4.7 e GDScript
- Krita
- Claude Code (Anthropic)
- Git, Git LFS e GitHub

## Agradecimentos

- Às lendas do folclore brasileiro.
- A todo mundo que jogou e testou o Curupira.

## Godot Engine

O jogo usa o Godot Engine, distribuído sob a licença MIT. A tela de créditos mostra o texto
abaixo, lido do próprio motor (`Engine.get_license_text()`).

```
Copyright (c) 2014-present Godot Engine contributors (see AUTHORS.md).
Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

O motor também inclui bibliotecas de terceiros (FreeType, ENet, mbedTLS e outras), cada uma
com a sua licença. A lista completa está no
[COPYRIGHT.txt do Godot](https://github.com/godotengine/godot/blob/master/COPYRIGHT.txt) e em
`Engine.get_copyright_info()`.
