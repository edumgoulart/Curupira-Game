class_name ArteFresca
## Carrega um PNG que anda junto com um .json do gerador (atlas do mapa, fundo do treino) sem
## deixar os dois se desencontrarem.
##
## O problema: o .json é lido direto do disco, mas o PNG vem da importação do editor (.godot/).
## Quando o gerador exporta de novo com o jogo aberto, ou antes de o editor reimportar (ele só
## reimporta quando a janela dele ganha o foco), o jogo junta o .json novo com a imagem velha, e cada
## recorte pega o desenho errado (placas viram bandeiras, o Saci vira fumaça...).
##
## A solução: rodando pelo editor, lê o PNG do próprio arquivo, que é sempre o mesmo que o .json. No
## jogo exportado os arquivos não mudam, então usa a importação normal (e o PNG cru nem vai junto).


## A textura do PNG: crua no editor, importada no jogo exportado.
static func textura(caminho: String) -> Texture2D:
	var imagem: Image = _imagem_crua(caminho)
	if imagem == null:
		return load(caminho)
	return ImageTexture.create_from_image(imagem)


## A imagem do PNG (para ler pixel a pixel, como a máscara de onde dá para andar).
static func imagem(caminho: String) -> Image:
	var crua: Image = _imagem_crua(caminho)
	if crua != null:
		return crua
	return (load(caminho) as Texture2D).get_image()


static func _imagem_crua(caminho: String) -> Image:
	if not OS.has_feature("editor") or not FileAccess.file_exists(caminho):
		return null
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(caminho)
	var imagem := Image.new()
	if bytes.is_empty() or imagem.load_png_from_buffer(bytes) != OK:
		return null
	return imagem
