# -*- coding: utf-8 -*-
"""Gera a apresentacao final do projeto Team Shannon (PI III).
Na raiz: python entregas/entrega-2-final/apresentacao-final/gerar-apresentacao.py
"""
from __future__ import annotations

from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import PP_ALIGN
from pptx.util import Inches, Pt

OUT = Path(__file__).resolve().parent / "apresentacao-final-shannon.pptx"
REPO_URL = "https://github.com/danilopradooficial/projetointegrador3"
QR_PATH = Path(__file__).resolve().parent / "qr-repositorio.png"
GRAF = Path(__file__).resolve().parent / "graficos"

NAVY = RGBColor(0x0A, 0x2E, 0x42)
AZUL = RGBColor(0x1B, 0x6B, 0x93)
TEAL = RGBColor(0x1A, 0x8A, 0x7A)
LARANJA = RGBColor(0xE0, 0x6D, 0x3A)
AREIA = RGBColor(0xF7, 0xF3, 0xEE)
BRANCO = RGBColor(0xFF, 0xFF, 0xFF)
CINZA = RGBColor(0x3D, 0x4A, 0x54)
NEVOA = RGBColor(0xD9, 0xE4, 0xEC)
SOFT = RGBColor(0xEE, 0xF4, 0xF7)

W, H = Inches(13.333), Inches(7.5)
TOTAL = 20
FONT = "Calibri"


def run(p, text, size=18, bold=False, color=CINZA, align=None):
    r = p.add_run()
    r.text = text
    r.font.size = Pt(size)
    r.font.bold = bold
    r.font.color.rgb = color
    r.font.name = FONT
    if align is not None:
        p.alignment = align
    return r


def rect(slide, l, t, w, h, fill, line=None):
    s = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, l, t, w, h)
    s.fill.solid()
    s.fill.fore_color.rgb = fill
    if line is None:
        s.line.fill.background()
    else:
        s.line.color.rgb = line
    return s


def round_rect(slide, l, t, w, h, fill, line=None):
    s = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, l, t, w, h)
    s.fill.solid()
    s.fill.fore_color.rgb = fill
    if line is None:
        s.line.fill.background()
    else:
        s.line.color.rgb = line
    return s


def txt(slide, l, t, w, h, lines, size=18, bold=False, color=CINZA, align=PP_ALIGN.LEFT, after=8):
    box = slide.shapes.add_textbox(l, t, w, h)
    tf = box.text_frame
    tf.word_wrap = True
    for i, line in enumerate(lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.space_after = Pt(after)
        if align is not None:
            p.alignment = align
        run(p, line, size=size, bold=bold, color=color)
    return box


def headline(slide, title, subtitle=None):
    rect(slide, 0, 0, W, Inches(0.08), TEAL)
    # largura menor à direita para não colidir com o badge da pessoa
    txt(slide, Inches(0.6), Inches(0.22), Inches(9.5), Inches(0.6), [title], size=26, bold=True, color=NAVY, after=0)
    rect(slide, Inches(0.6), Inches(0.88), Inches(0.7), Inches(0.07), LARANJA)
    if subtitle:
        txt(slide, Inches(0.6), Inches(1.02), Inches(12.0), Inches(0.42), [subtitle], size=15, color=AZUL, after=0)


def footer(slide, n):
    rect(slide, 0, H - Inches(0.42), W, Inches(0.42), NAVY)
    box = slide.shapes.add_textbox(Inches(0.5), H - Inches(0.38), Inches(10), Inches(0.32))
    p = box.text_frame.paragraphs[0]
    run(p, f"Team Shannon   ·   Projeto Integrador III   ·   {n}/{TOTAL}", size=11, color=BRANCO)
    box2 = slide.shapes.add_textbox(Inches(11.2), H - Inches(0.38), Inches(1.7), Inches(0.32))
    p2 = box2.text_frame.paragraphs[0]
    p2.alignment = PP_ALIGN.RIGHT
    run(p2, "Fatec RL", size=11, color=NEVOA, align=PP_ALIGN.RIGHT)


def bg(slide, color=AREIA):
    rect(slide, 0, 0, W, H, color)


def blank(prs):
    return prs.slides.add_slide(prs.slide_layouts[6])


def card(slide, l, t, w, h, label, value, tip=""):
    round_rect(slide, l, t, w, h, BRANCO)
    rect(slide, l, t, Inches(0.12), h, TEAL)
    txt(slide, l + Inches(0.3), t + Inches(0.2), w - Inches(0.45), Inches(0.35), [label], size=13, color=AZUL, after=0)
    txt(slide, l + Inches(0.3), t + Inches(0.55), w - Inches(0.45), Inches(0.7), [value], size=26, bold=True, color=NAVY, after=0)
    if tip:
        txt(slide, l + Inches(0.3), t + Inches(1.2), w - Inches(0.45), Inches(0.7), [tip], size=13, color=CINZA, after=0)


def takeaway(slide, text, top=Inches(5.85)):
    round_rect(slide, Inches(0.5), top, Inches(12.3), Inches(0.9), SOFT)
    txt(
        slide,
        Inches(0.75),
        top + Inches(0.2),
        Inches(11.8),
        Inches(0.55),
        [f"Em uma frase: {text}"],
        size=15,
        bold=True,
        color=NAVY,
        after=0,
    )


def story_bullets(slide, items, l=Inches(0.6), t=Inches(1.5), w=Inches(12), size=17, step=0.72):
    y = t
    for item in items:
        round_rect(slide, l, y + Inches(0.08), Inches(0.16), Inches(0.16), LARANJA)
        txt(slide, l + Inches(0.35), y, w - Inches(0.4), Inches(0.7), [item], size=size, color=CINZA, after=0)
        y += Inches(step)
    return y


def person_badge(slide, nome):
    round_rect(slide, Inches(10.4), Inches(0.25), Inches(2.4), Inches(0.45), NAVY)
    txt(slide, Inches(10.45), Inches(0.32), Inches(2.3), Inches(0.35), [nome], size=14, bold=True, color=BRANCO, align=PP_ALIGN.CENTER, after=0)


def pic(slide, path: Path, l, t, w=None, h=None):
    """Insere imagem preservando proporção (nunca achata).

    Se w e h forem dados, a figura cabe DENTRO da caixa sem distorcer
    e é centralizada nesse retângulo.
    """
    if not path.exists():
        return None
    from PIL import Image

    iw, ih = Image.open(path).size
    aspect = iw / float(ih)
    if w is not None and h is not None:
        box_a = w / float(h)
        if aspect >= box_a:
            nh = w / aspect
            top = t + (h - nh) / 2
            return slide.shapes.add_picture(str(path), l, top, width=w, height=nh)
        nw = h * aspect
        left = l + (w - nw) / 2
        return slide.shapes.add_picture(str(path), left, t, width=nw, height=h)
    if w is not None:
        return slide.shapes.add_picture(str(path), l, t, width=w, height=w / aspect)
    if h is not None:
        return slide.shapes.add_picture(str(path), l, t, width=h * aspect, height=h)
    return slide.shapes.add_picture(str(path), l, t)


def build():
    prs = Presentation()
    prs.slide_width = W
    prs.slide_height = H

    # ========== 1 CAPA ==========
    s = blank(prs)
    bg(s, NAVY)
    rect(s, Inches(8.8), 0, Inches(4.6), H, AZUL)
    rect(s, 0, Inches(6.6), W, Inches(0.9), TEAL)
    txt(s, Inches(0.7), Inches(1.5), Inches(7.5), Inches(0.4), ["TEAM SHANNON"], size=14, bold=True, color=LARANJA, after=0)
    txt(
        s,
        Inches(0.7),
        Inches(2.0),
        Inches(7.8),
        Inches(2.4),
        ["Como achar a frase\ncerta sobre o\nPorto de Santos?"],
        size=34,
        bold=True,
        color=BRANCO,
        after=6,
    )
    txt(
        s,
        Inches(0.7),
        Inches(4.7),
        Inches(7.5),
        Inches(1.0),
        [
            "Do corpus wiki ao motor que responde em segundos",
        ],
        size=16,
        color=NEVOA,
        after=4,
    )
    txt(
        s,
        Inches(9.2),
        Inches(2.2),
        Inches(3.8),
        Inches(3.2),
        [
            "Apresentação final",
            "",
            "Projeto Integrador III",
            "",
            "Prof. Dr. João Paulo",
            "Ferreira de Mello",
            "",
            "Fatec Rubens Lara",
        ],
        size=15,
        color=BRANCO,
        after=2,
    )
    txt(s, Inches(0.7), Inches(6.8), Inches(12), Inches(0.4), ["Ciência de Dados  ·  2026"], size=14, bold=True, color=BRANCO, after=0)

    # ========== 2 QUEM SOMOS ==========
    s = blank(prs)
    bg(s)
    headline(s, "Quem somos", "Três papéis, uma pergunta em comum")
    nomes = [
        ("Adriane", "da Costa Santos", "O material", "Montou o corpus e o gabarito humano"),
        ("Victória", "Cabral Quintério", "As técnicas", "Comparou métodos e mostrou o que falha"),
        ("Danilo", "Prado de Lima Silva", "O produto", "Empacotou o motor e a demo ao vivo"),
    ]
    for i, (a, b, papel, tip) in enumerate(nomes):
        x = Inches(0.6) + i * Inches(4.15)
        round_rect(s, x, Inches(1.55), Inches(3.9), Inches(3.9), BRANCO)
        rect(s, x, Inches(1.55), Inches(3.9), Inches(0.9), NAVY)
        txt(s, x + Inches(0.25), Inches(1.75), Inches(3.4), Inches(0.55), [a], size=22, bold=True, color=BRANCO, after=0)
        txt(s, x + Inches(0.25), Inches(2.7), Inches(3.4), Inches(0.7), [b], size=15, color=CINZA, after=4)
        txt(s, x + Inches(0.25), Inches(3.6), Inches(3.4), Inches(0.5), [papel], size=16, bold=True, color=TEAL, after=0)
        txt(s, x + Inches(0.25), Inches(4.3), Inches(3.4), Inches(0.8), [tip], size=14, color=CINZA, after=0)
    footer(s, 2)

    # ========== 3 AGENDA ==========
    s = blank(prs)
    bg(s)
    headline(s, "O que vamos contar hoje", "Três atos: material → técnicas → produto")
    passos = [
        ("01", "Adriane", "De onde vêm as respostas", "Porto, frases, endereços e julgamento"),
        ("02", "Victória", "Como o motor aprendeu a ranquear", "Funil, dois estágios e o Rocchio no topo"),
        ("03", "Danilo", "O que entregamos de verdade", "Arquitetura, placar, demo em um clique"),
    ]
    for i, (num, quem, tit, desc) in enumerate(passos):
        y = Inches(1.55) + i * Inches(1.35)
        round_rect(s, Inches(0.6), y, Inches(12.1), Inches(1.2), BRANCO)
        round_rect(s, Inches(0.8), y + Inches(0.25), Inches(1.0), Inches(0.7), TEAL if i == 1 else NAVY)
        tb = s.shapes.add_textbox(Inches(0.8), y + Inches(0.38), Inches(1.0), Inches(0.5))
        p = tb.text_frame.paragraphs[0]
        p.alignment = PP_ALIGN.CENTER
        run(p, num, size=18, bold=True, color=BRANCO)
        txt(s, Inches(2.1), y + Inches(0.2), Inches(9.5), Inches(0.35), [f"{tit}  ·  {quem}"], size=20, bold=True, color=NAVY, after=0)
        txt(s, Inches(2.1), y + Inches(0.65), Inches(10), Inches(0.4), [desc], size=15, color=CINZA, after=0)
    footer(s, 3)

    # ========== 4 POR QUE PORTO ==========
    s = blank(prs)
    bg(s)
    headline(s, "Por que o Porto de Santos?", "Um problema local, com fonte aberta e três vozes")
    person_badge(s, "Adriane")
    left = [
        "É o eixo da Baixada: o tema é nosso quintal.",
        "Fonte: Wikipédia (aberta e citável).",
        "Três páginas: o porto, quem administra e o fundador.",
        "Quem pergunta: aluno, jornalista, analista…",
    ]
    story_bullets(s, left, l=Inches(0.5), t=Inches(1.5), w=Inches(6.3), size=16, step=0.78)
    # tres cards visuais a direita
    for i, (tit, sub, cor) in enumerate(
        [
            ("Porto", "onde fica e como opera", NAVY),
            ("Autoridade", "quem administra", AZUL),
            ("Fundador", "Francisco de Paula Ribeiro", TEAL),
        ]
    ):
        y = Inches(1.5) + i * Inches(1.2)
        round_rect(s, Inches(7.1), y, Inches(5.5), Inches(1.05), BRANCO)
        rect(s, Inches(7.1), y, Inches(0.18), Inches(1.05), cor)
        txt(s, Inches(7.5), y + Inches(0.18), Inches(4.8), Inches(0.38), [tit], size=18, bold=True, color=NAVY, after=0)
        txt(s, Inches(7.5), y + Inches(0.55), Inches(4.8), Inches(0.38), [sub], size=14, color=CINZA, after=0)
    takeaway(s, "Queremos a frase certa — não o artigo inteiro.")
    footer(s, 4)

    # ========== 5 UNIDADE = FRASE ==========
    s = blank(prs)
    bg(s)
    headline(s, "A unidade é a frase", "Porque devolver o artigo inteiro não resolve")
    person_badge(s, "Adriane")
    left = [
        "Artigo grande esconde a resposta no meio.",
        "Quebramos em frases: cada uma pode responder sozinha.",
        "O motor devolve o trecho útil, não um bloco enorme.",
        "A mesma regra vale do começo ao motor final.",
    ]
    story_bullets(s, left, l=Inches(0.5), t=Inches(1.5), w=Inches(6.3), size=16, step=0.78)
    pic(s, GRAF / "07-exemplo-resposta.png", Inches(6.9), Inches(1.45), w=Inches(5.8), h=Inches(4.1))
    takeaway(s, "Recuperar frase = recuperar resposta.")
    footer(s, 5)

    # ========== 6 IDS ==========
    s = blank(prs)
    bg(s)
    headline(s, "Cada frase tem um endereço", "d1.1, d2.1, d3.1… para julgar e comparar com justiça")
    person_badge(s, "Adriane")
    left = [
        "d1 = Porto · d2 = Autoridade · d3 = Fundador.",
        "O número depois do ponto é a ordem da frase.",
        "Esse ID nunca muda: rankings e gabarito falam a mesma língua.",
    ]
    story_bullets(s, left, l=Inches(0.5), t=Inches(1.5), w=Inches(6.2), size=16, step=0.85)
    pic(s, GRAF / "09-ids-canonicos.png", Inches(6.9), Inches(1.45), w=Inches(5.8), h=Inches(4.1))
    takeaway(s, "Sem endereço fixo, não dá para medir quem acertou.")
    footer(s, 6)

    # ========== 7 CARA DO CORPUS ==========
    s = blank(prs)
    bg(s)
    headline(s, "A cara do corpus", "122 frases: pequeno o bastante para julgar, grande o bastante para comparar")
    person_badge(s, "Adriane")
    card(s, Inches(0.5), Inches(1.4), Inches(3.9), Inches(1.85), "Frases", "122", "índice completo")
    card(s, Inches(4.65), Inches(1.4), Inches(3.9), Inches(1.85), "Tamanho típico", "~26", "palavras por frase")
    card(s, Inches(8.8), Inches(1.4), Inches(3.9), Inches(1.85), "Vocabulário", "~870", "raízes em português")
    # caixa larga sob os cards — pic() mantém proporção
    pic(s, GRAF / "01-corpus-por-artigo.png", Inches(1.4), Inches(3.45), w=Inches(10.5), h=Inches(2.2))
    footer(s, 7)

    # ========== 8 JULGAMENTO ==========
    s = blank(prs)
    bg(s)
    headline(s, "Como sabemos se o motor acertou?", "Três pessoas leram e deram nota — o gabarito do projeto")
    person_badge(s, "Adriane")
    story_bullets(
        s,
        [
            "Criamos perguntas reais (onde fica? quem administra? quem fundou?).",
            "Três juízes marcaram: irrelevante · parcialmente · relevante.",
            "Só o grau máximo conta como “acertou” no placar.",
            "Sem esse gabarito, qualquer técnica vira opinião.",
        ],
        t=Inches(1.5),
        size=17,
        step=0.8,
    )
    takeaway(s, "Corpus + julgamento humano = base honesta para todas as técnicas.")
    footer(s, 8)

    # ========== 9 FUNIL ==========
    s = blank(prs)
    bg(s)
    headline(s, "O caminho das técnicas", "Cada aula corrigiu a anterior — e o placar subiu")
    person_badge(s, "Victória")
    left = [
        "Começamos simples: palavras em comum.",
        "BM25: respeita saturação e tamanho da frase.",
        "LSA: captura sinônimos e temas próximos.",
        "Híbrido: junta o melhor dos dois mundos.",
    ]
    story_bullets(s, left, l=Inches(0.5), t=Inches(1.5), w=Inches(6.2), size=16, step=0.78)
    pic(s, GRAF / "02-funil-map.png", Inches(6.9), Inches(1.45), w=Inches(5.8), h=Inches(4.1))
    takeaway(s, "O híbrido venceu no desenvolvimento: foi a escolha do estágio 1.")
    footer(s, 9)

    # ========== 10 DOIS ESTAGIOS ==========
    s = blank(prs)
    bg(s)
    headline(s, "Dois passos, como na vida real", "Primeiro achar candidatos; depois afinar só o topo")
    person_badge(s, "Victória")
    pic(s, GRAF / "03-pipeline-dois-estagios.png", Inches(0.6), Inches(1.5), w=Inches(12.1), h=Inches(4.0))
    takeaway(s, "Barato no corpus todo; cuidado especial só nas 5 primeiras frases.")
    footer(s, 10)

    # ========== 11 ROCCHIO ==========
    s = blank(prs)
    bg(s)
    headline(s, "E se a gente “melhorasse” a pergunta?", "Rocchio reescreve a consulta com o que veio no topo")
    person_badge(s, "Victória")
    left = [
        "Ideia: puxar a pergunta na direção das frases que já parecem boas.",
        "Barato: usa só o topo, sem varrer tudo de novo.",
        "Risco: se o topo estiver errado, a pergunta deriva.",
    ]
    story_bullets(s, left, l=Inches(0.5), t=Inches(1.5), w=Inches(6.2), size=16, step=0.78)
    pic(s, GRAF / "04-rocchio-vs-hibrido.png", Inches(6.9), Inches(1.45), w=Inches(5.8), h=Inches(4.1))
    takeaway(s, "No Porto, Rocchio no topo perdeu para o híbrido limpo.")
    footer(s, 11)

    # ========== 12 QUERY DRIFT ==========
    s = blank(prs)
    bg(s)
    headline(s, "Quando o topo mente", "Query drift: a consulta vai para o lado errado")
    person_badge(s, "Victória")
    left = [
        "Termos ruins do topo entram na nova pergunta.",
        "No caso q05, a qualidade caiu cerca de 0,25.",
        "Expandir sem juízo humano é rápido — e perigoso.",
        "Decisão: no motor final, Rocchio fica de fora.",
    ]
    story_bullets(s, left, l=Inches(0.5), t=Inches(1.5), w=Inches(6.2), size=16, step=0.75)
    pic(s, GRAF / "05-query-drift.png", Inches(6.9), Inches(1.45), w=Inches(5.8), h=Inches(4.1))
    takeaway(s, "Aprendemos mais com o que falhou do que com o que acertou.")
    footer(s, 12)

    # ========== 13 PROXIMIDADE ==========
    s = blank(prs)
    bg(s)
    headline(s, "O que colocamos no segundo estágio", "Proximidade: palavras da pergunta perto umas das outras")
    person_badge(s, "Victória")
    card(s, Inches(0.5), Inches(1.5), Inches(3.9), Inches(2.15), "Olhamos só", "top-5", "cabeça do ranking")
    card(s, Inches(4.65), Inches(1.5), Inches(3.9), Inches(2.15), "Janela", "3", "palavras próximas na frase")
    card(s, Inches(8.8), Inches(1.5), Inches(3.9), Inches(2.15), "MAP no dev", "0,366", "melhor que Rocchio")
    story_bullets(
        s,
        [
            "Frase em que “porto” e “santos” aparecem juntos sobe.",
            "É um brinquedo didático do rerank — barato e explicável.",
        ],
        t=Inches(3.9),
        size=16,
        step=0.7,
    )
    takeaway(s, "Proximidade ganhou do Rocchio no mesmo estágio 1.")
    footer(s, 13)

    # ========== 14 ARQUITETURA ==========
    s = blank(prs)
    bg(s)
    headline(s, "Onde mora o motor", "Uma pasta, uma configuração, uma demo")
    person_badge(s, "Danilo")
    pic(s, GRAF / "08-arquitetura.png", Inches(0.6), Inches(1.5), w=Inches(12.1), h=Inches(4.0))
    takeaway(s, "O que a demo roda é o mesmo motor medido no placar.")
    footer(s, 14)

    # ========== 15 MOTOR FINAL ==========
    s = blank(prs)
    bg(s)
    headline(s, "Receita do motor final", "Híbrido para achar · proximidade para afinar")
    person_badge(s, "Danilo")
    card(s, Inches(0.5), Inches(1.4), Inches(4.0), Inches(2.1), "Estágio 1", "Híbrido", "BM25 + LSA fundidos")
    card(s, Inches(4.7), Inches(1.4), Inches(4.0), Inches(2.1), "Estágio 2", "Top-5", "só a cabeça do ranking")
    card(s, Inches(8.9), Inches(1.4), Inches(3.9), Inches(2.1), "Janela", "3", "proximidade dos termos")
    story_bullets(
        s,
        [
            "Escolhemos no desenvolvimento; relatamos o teste uma vez.",
            "Sem “retocar” depois de ver o número do teste.",
        ],
        t=Inches(3.8),
        size=16,
        step=0.58,
    )
    takeaway(s, "Produto = híbrido + proximidade no top-5.")
    footer(s, 15)

    # ========== 16 PLACAR ==========
    s = blank(prs)
    bg(s)
    headline(s, "O placar completo", "Sobe no desenvolvimento · cai um pouco no teste")
    person_badge(s, "Danilo")
    left = [
        "No treino interno: proximidade ajuda (0,350 → 0,366).",
        "No teste: cai um pouco (0,487 → 0,459).",
        "Exemplo bom: “porto organizado” sobe com a proximidade.",
        "Exemplo duro: localização sofre quando sobem frases genéricas.",
    ]
    story_bullets(s, left, l=Inches(0.5), t=Inches(1.5), w=Inches(6.2), size=15, step=0.78)
    pic(s, GRAF / "06-placar-dev-teste.png", Inches(6.9), Inches(1.45), w=Inches(5.8), h=Inches(4.1))
    takeaway(s, "Honestidade do protocolo: uma escolha, um relato.")
    footer(s, 16)

    # ========== 17 COMO RODAR ==========
    s = blank(prs)
    bg(s)
    headline(s, "Como rodar na hora da banca", "Dois cliques — ou um comando")
    person_badge(s, "Danilo")
    round_rect(s, Inches(0.5), Inches(1.4), Inches(6.0), Inches(3.9), BRANCO)
    rect(s, Inches(0.5), Inches(1.4), Inches(6.0), Inches(0.75), NAVY)
    txt(s, Inches(0.75), Inches(1.55), Inches(5.5), Inches(0.5), ["Opção fácil"], size=18, bold=True, color=BRANCO, after=0)
    txt(
        s,
        Inches(0.8),
        Inches(2.45),
        Inches(5.4),
        Inches(2.6),
        [
            "1. Abra a pasta build-final",
            "2. Dê dois cliques em iniciar.bat",
            "3. Escolha a demo ou digite uma pergunta",
        ],
        size=16,
        color=CINZA,
        after=10,
    )
    round_rect(s, Inches(6.8), Inches(1.4), Inches(5.9), Inches(3.9), BRANCO)
    rect(s, Inches(6.8), Inches(1.4), Inches(5.9), Inches(0.75), TEAL)
    txt(s, Inches(7.05), Inches(1.55), Inches(5.4), Inches(0.5), ["No terminal"], size=18, bold=True, color=BRANCO, after=0)
    txt(
        s,
        Inches(7.1),
        Inches(2.45),
        Inches(5.4),
        Inches(2.6),
        [
            "cd .../build-final",
            "Rscript demo.R",
            'Rscript buscar.R "sua pergunta"',
        ],
        size=16,
        color=CINZA,
        after=10,
    )
    takeaway(s, "Precisa de R + pacote SnowballC. O resto já está na pasta estrutura.")
    footer(s, 17)

    # ========== 18 ROTEIRO DEMO ==========
    s = blank(prs)
    bg(s)
    headline(s, "Roteiro da demo ao vivo", "Três perguntas da ficha — lugar, gestão e fundador")
    person_badge(s, "Danilo")
    consultas = [
        ("1", "Onde fica?", "localizacao porto santos guarujá cubatão"),
        ("2", "Quem administra?", "quem administra porto santos autoridade"),
        ("3", "Quem fundou?", "francisco de paula ribeiro porto"),
    ]
    for i, (num, eixo, texto) in enumerate(consultas):
        y = Inches(1.4) + i * Inches(1.15)
        round_rect(s, Inches(0.55), y, Inches(12.2), Inches(1.0), BRANCO)
        round_rect(s, Inches(0.7), y + Inches(0.2), Inches(1.1), Inches(0.6), TEAL)
        tb = s.shapes.add_textbox(Inches(0.7), y + Inches(0.3), Inches(1.1), Inches(0.45))
        p = tb.text_frame.paragraphs[0]
        p.alignment = PP_ALIGN.CENTER
        run(p, num, size=18, bold=True, color=BRANCO)
        txt(s, Inches(2.1), y + Inches(0.15), Inches(10), Inches(0.35), [eixo], size=18, bold=True, color=NAVY, after=0)
        txt(s, Inches(2.1), y + Inches(0.55), Inches(10), Inches(0.3), [texto], size=14, color=CINZA, after=0)
    takeaway(s, "Próximo passo natural: Learning to Rank no lugar do brinquedo de proximidade.")
    footer(s, 18)

    # ========== 19 APRENDIZADOS ==========
    s = blank(prs)
    bg(s)
    headline(s, "O que levamos deste projeto", "Três aprendizados, um por bloco")
    aprendizados = [
        ("Adriane · material", "Frase + endereço fixo + julgamento a três: sem isso não há motor mensurável."),
        ("Victória · técnicas", "O que falha ensina: Rocchio mostrou drift; o híbrido + proximidade ficou no placar."),
        ("Danilo · produto", "Uma config, uma demo: o artigo e a apresentação falam o mesmo motor."),
    ]
    for i, (tit, desc) in enumerate(aprendizados):
        y = Inches(1.5) + i * Inches(1.25)
        round_rect(s, Inches(0.55), y, Inches(12.2), Inches(1.1), BRANCO)
        rect(s, Inches(0.55), y, Inches(0.15), Inches(1.1), LARANJA if i == 1 else (TEAL if i == 2 else NAVY))
        txt(s, Inches(1.0), y + Inches(0.18), Inches(11.4), Inches(0.35), [tit], size=17, bold=True, color=NAVY, after=0)
        txt(s, Inches(1.0), y + Inches(0.55), Inches(11.4), Inches(0.4), [desc], size=15, color=CINZA, after=0)
    footer(s, 19)

    # ========== 20 OBRIGADO ==========
    s = blank(prs)
    bg(s, NAVY)
    rect(s, 0, Inches(5.8), W, Inches(1.7), TEAL)
    txt(s, Inches(0.7), Inches(1.6), Inches(8.2), Inches(1), ["Obrigado"], size=54, bold=True, color=BRANCO, after=0)
    txt(s, Inches(0.7), Inches(2.85), Inches(8.2), Inches(0.5), ["Perguntas?"], size=22, color=NEVOA, after=0)
    txt(
        s,
        Inches(0.7),
        Inches(3.55),
        Inches(8.2),
        Inches(0.5),
        ["github.com/danilopradooficial/projetointegrador3"],
        size=16,
        bold=True,
        color=LARANJA,
        after=0,
    )
    txt(
        s,
        Inches(0.7),
        Inches(4.2),
        Inches(8.2),
        Inches(0.45),
        ["Aponte a câmera para o QR e abra o repositório"],
        size=14,
        color=NEVOA,
        after=0,
    )
    qr_file = ensure_qr(REPO_URL, QR_PATH)
    round_rect(s, Inches(9.55), Inches(1.55), Inches(3.15), Inches(3.55), BRANCO)
    s.shapes.add_picture(str(qr_file), Inches(9.75), Inches(1.75), Inches(2.75), Inches(2.75))
    txt(
        s,
        Inches(9.55),
        Inches(4.6),
        Inches(3.15),
        Inches(0.35),
        ["QR do GitHub"],
        size=12,
        bold=True,
        color=NAVY,
        align=PP_ALIGN.CENTER,
        after=0,
    )
    txt(
        s,
        Inches(0.8),
        Inches(6.2),
        Inches(11.7),
        Inches(0.8),
        ["Team Shannon  ·  Prof. Dr. João Paulo Ferreira de Mello  ·  Fatec Rubens Lara"],
        size=15,
        bold=True,
        color=BRANCO,
        align=PP_ALIGN.CENTER,
        after=0,
    )

    prs.save(OUT)
    print(f"OK -> {OUT}")
    print(f"slides = {len(prs.slides)}")
    export_pdf(OUT)


def ensure_qr(url: str, path: Path) -> Path:
    import qrcode

    img = qrcode.make(url, border=2)
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)
    return path


def export_pdf(pptx_path: Path) -> None:
    pdf_path = pptx_path.with_suffix(".pdf")
    try:
        import win32com.client  # type: ignore
    except ImportError:
        win32com = None
    try:
        if win32com is not None:
            pp = win32com.client.Dispatch("PowerPoint.Application")
            try:
                pp.Visible = 1
            except Exception:
                pass
            pres = pp.Presentations.Open(str(pptx_path), WithWindow=False)
            pres.SaveAs(str(pdf_path), 32)
            pres.Close()
            pp.Quit()
        else:
            import subprocess

            ps = (
                f'$pp=New-Object -ComObject PowerPoint.Application; '
                f'$p=$pp.Presentations.Open(\"{pptx_path}\",$true,$false,$false); '
                f'$p.SaveAs(\"{pdf_path}\",32); $p.Close(); $pp.Quit()'
            )
            subprocess.run(
                ["powershell", "-NoProfile", "-Command", ps],
                check=True,
                capture_output=True,
            )
        print(f"PDF -> {pdf_path}")
    except Exception as e:
        print(f"AVISO: PDF nao gerado ({e}). Abra o PPTX e exporte manualmente.")


if __name__ == "__main__":
    # garante graficos atualizados
    import subprocess
    import sys

    g = Path(__file__).resolve().parent / "gerar-graficos.py"
    if g.exists():
        subprocess.run([sys.executable, str(g)], check=False)
    build()
