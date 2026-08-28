BASE_NAME=index
OUTPUT=_build

html: prepare
	cp -R images $(OUTPUT)/html
	asciidoctor *.adoc -D $(OUTPUT)/html

pdf: prepare
	asciidoctor -a pdf-style=Monarc-theme.yml \
		-r asciidoctor-pdf -b pdf *.adoc \
		-o $(OUTPUT)/pdf/technical-guide.pdf

prepare:
	mkdir -p $(OUTPUT)

clean:
	rm -Rf $(OUTPUT)

serve:
	"$(shell which xdg-open || which open || which x-www-browser)" \
		http://localhost:8000/$(OUTPUT)/html
	python3 -m http.server 8000
# Alvos da versão editável em Word (.docx). Acrescentar ao Makefile do guia:
#     cat tools/docx/makefile-fragmento.mk >> Makefile
# Ajustar ENTRADA e SAIDA ao guia; OUTPUT é a pasta de build (por norma _build).

ENTRADA?=index.adoc
SAIDA?=$(OUTPUT)/technical-guide.docx
SOFFICE?=libreoffice

docx: prepare
	ruby tools/docx/adoc2docx.rb $(ENTRADA) $(SAIDA)

# Verifica a integridade do pacote (o que faz o Word pedir recuperação).
docx-verificar: docx
	python3 tools/docx/verificar.py $(SAIDA) $(XSD)

# Recalcula os números de página do índice e da lista de figuras.
docx-pages: docx
	$(SOFFICE) --headless --norestore --convert-to pdf \
		--outdir $(OUTPUT)/paginacao $(SAIDA)
	ruby tools/docx/paginate.rb \
		$(OUTPUT)/paginacao/$(notdir $(basename $(SAIDA))).pdf \
		$(basename $(SAIDA)).entradas.json tools/docx/pages.json
	$(MAKE) docx
