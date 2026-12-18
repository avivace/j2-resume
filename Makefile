# the data to render: make timeline DATA=sample.json
DATA ?= data.json

all: pdf timeline base-pdf

pdf:
	python3 j2tex.py -i $(DATA) -t template-redinter.tex -o resume.tex
	xelatex resume.tex

# two-column layout with the dates on a timeline
timeline:
	python3 j2tex.py -i $(DATA) -t template-timeline.tex -o resume-timeline.tex
	xelatex resume-timeline.tex

base-pdf:
	python3 j2tex.py -i $(DATA) -t template-nonfancy.tex -o base-resume.tex
	pdflatex base-resume.tex

clean:
	rm -f *resume.tex resume-timeline.tex
	rm -f *.log *.aux *.out
