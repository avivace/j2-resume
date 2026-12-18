# the data to render: make pdf DATA=sample.json
DATA ?= data.json

all: pdf base-pdf

pdf:
	python3 j2tex.py -i $(DATA) -t template-redinter.tex -o resume.tex
	xelatex resume.tex

base-pdf:
	python3 j2tex.py -i $(DATA) -t template-nonfancy.tex -o base-resume.tex
	pdflatex base-resume.tex

clean:
	rm -f *resume.tex
	rm -f *.log *.aux *.out
