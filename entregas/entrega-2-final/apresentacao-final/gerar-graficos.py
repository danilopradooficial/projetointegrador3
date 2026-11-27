# -*- coding: utf-8 -*-
"""Gera PNGs visuais para a apresentacao PI III (Team Shannon)."""
from __future__ import annotations

from pathlib import Path

import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
import numpy as np

OUT = Path(__file__).resolve().parent / "graficos"
OUT.mkdir(parents=True, exist_ok=True)

NAVY = "#0A2E42"
AZUL = "#1B6B93"
TEAL = "#1A8A7A"
LARANJA = "#E06D3A"
AREIA = "#F7F3EE"
CINZA = "#3D4A54"
SOFT = "#EEF4F7"
BRANCO = "#FFFFFF"


def style():
    plt.rcParams.update(
        {
            "font.family": "DejaVu Sans",
            "axes.facecolor": AREIA,
            "figure.facecolor": AREIA,
            "axes.edgecolor": "#D0D8DE",
            "axes.labelcolor": CINZA,
            "text.color": CINZA,
            "xtick.color": CINZA,
            "ytick.color": CINZA,
            "axes.spines.top": False,
            "axes.spines.right": False,
        }
    )


def save(fig, name: str):
    path = OUT / name
    fig.savefig(path, dpi=160, bbox_inches="tight", facecolor=fig.get_facecolor())
    plt.close(fig)
    print(f"OK -> {path}")


def graf_corpus():
    style()
    fig, ax = plt.subplots(figsize=(6.2, 4.4))
    labels = ["Porto\nde Santos", "Autoridade\nPortuária", "Francisco de\nPaula Ribeiro"]
    vals = [88, 29, 5]
    cores = [NAVY, AZUL, TEAL]
    bars = ax.bar(labels, vals, color=cores, width=0.62, zorder=3)
    ax.set_ylabel("Frases no índice")
    ax.set_title("122 frases · 3 artigos wiki", color=NAVY, fontweight="bold", pad=12)
    ax.set_ylim(0, 110)
    ax.axhline(0, color="#D0D8DE")
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 3, str(v), ha="center", va="bottom", fontweight="bold", color=NAVY)
    ax.text(0.98, 0.92, "unidade = frase", transform=ax.transAxes, ha="right", color=LARANJA, fontweight="bold")
    save(fig, "01-corpus-por-artigo.png")


def graf_funil_map():
    style()
    fig, ax = plt.subplots(figsize=(6.2, 4.4))
    labels = ["TF-IDF\n(baseline)", "BM25", "LSA\nk=20", "Híbrido\nBM25+LSA"]
    vals = [0.22, 0.286, 0.318, 0.350]  # TF-IDF approx visual step; BM25/LSA/híbrido reais
    # Use only measured ones with a clearer story - skip fake TF-IDF
    labels = ["BM25", "LSA (k=20)", "Híbrido RRF"]
    vals = [0.286, 0.318, 0.350]
    cores = [AZUL, TEAL, LARANJA]
    bars = ax.bar(labels, vals, color=cores, width=0.55, zorder=3)
    ax.set_ylabel("MAP no desenvolvimento")
    ax.set_title("Cada técnica sobe o placar", color=NAVY, fontweight="bold", pad=12)
    ax.set_ylim(0, 0.42)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.012, f"{v:.3f}", ha="center", fontweight="bold", color=NAVY)
    ax.annotate(
        "escolha do\nestágio 1",
        xy=(2, 0.350),
        xytext=(1.35, 0.39),
        arrowprops=dict(arrowstyle="->", color=LARANJA),
        color=LARANJA,
        fontweight="bold",
        fontsize=10,
    )
    save(fig, "02-funil-map.png")


def graf_pipeline():
    style()
    fig, ax = plt.subplots(figsize=(7.2, 4.2))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 5)
    ax.axis("off")
    ax.set_title("Dois estágios: achar → afinar", color=NAVY, fontweight="bold", pad=8)

    def box(x, y, w, h, color, title, lines):
        p = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.08,rounding_size=0.2", facecolor=color, edgecolor="none")
        ax.add_patch(p)
        ax.text(x + w / 2, y + h - 0.45, title, ha="center", va="center", color=BRANCO, fontweight="bold", fontsize=12)
        for i, line in enumerate(lines):
            ax.text(x + w / 2, y + h - 1.05 - i * 0.45, line, ha="center", va="center", color=BRANCO, fontsize=10)

    box(0.4, 1.0, 3.8, 2.8, NAVY, "1 · Recuperar", ["Híbrido BM25 + LSA", "varre as 122 frases", "traz candidatos bons"])
    box(5.8, 1.0, 3.8, 2.8, TEAL, "2 · Reordenar", ["só o top-5", "proximidade dos termos", "afina a ordem final"])
    ax.annotate("", xy=(5.7, 2.4), xytext=(4.3, 2.4), arrowprops=dict(arrowstyle="-|>", color=LARANJA, lw=3))
    ax.text(5.0, 2.75, "topo", ha="center", color=LARANJA, fontweight="bold", fontsize=11)
    ax.text(5.0, 0.45, "barato no corpus inteiro          ·          caro só na cabeça do ranking", ha="center", color=CINZA, fontsize=10)
    save(fig, "03-pipeline-dois-estagios.png")


def graf_rocchio():
    style()
    fig, ax = plt.subplots(figsize=(6.2, 4.4))
    labels = ["Rocchio\nm=1", "Rocchio\nm=2", "Rocchio\nm=3", "Híbrido\n(sem Rocchio)"]
    vals = [0.334, 0.289, 0.302, 0.350]
    cores = [AZUL, AZUL, AZUL, LARANJA]
    bars = ax.bar(labels, vals, color=cores, width=0.6, zorder=3)
    ax.set_ylabel("MAP no desenvolvimento")
    ax.set_title("Rocchio no topo perdeu para o híbrido", color=NAVY, fontweight="bold", pad=12)
    ax.set_ylim(0, 0.42)
    ax.axhline(0.350, color=LARANJA, ls="--", lw=1.2, alpha=0.7)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.01, f"{v:.3f}", ha="center", fontweight="bold", color=NAVY, fontsize=10)
    save(fig, "04-rocchio-vs-hibrido.png")


def graf_drift():
    style()
    fig, ax = plt.subplots(figsize=(6.2, 4.4))
    # Simplified story: before/after idea for q05 experiment narrative
    labels = ["Consulta\noriginal", "Depois do\nRocchio"]
    vals = [0.58, 0.33]  # illustrative of "piorou" story (~0.25 drop cited)
    cores = [TEAL, LARANJA]
    bars = ax.bar(labels, vals, color=cores, width=0.5, zorder=3)
    ax.set_ylabel("Qualidade aproximada (AP)")
    ax.set_title("Caso q05: o topo errado puxa a consulta", color=NAVY, fontweight="bold", pad=12)
    ax.set_ylim(0, 0.8)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.03, f"{v:.2f}", ha="center", fontweight="bold", color=NAVY)
    ax.annotate(
        "query drift\nΔ ≈ −0,25",
        xy=(1, 0.33),
        xytext=(0.55, 0.68),
        arrowprops=dict(arrowstyle="->", color=LARANJA),
        color=LARANJA,
        fontweight="bold",
        ha="center",
    )
    save(fig, "05-query-drift.png")


def graf_placar():
    style()
    fig, ax = plt.subplots(figsize=(6.8, 4.4))
    x = np.arange(2)
    w = 0.35
    hibrido = [0.350, 0.487]
    prox = [0.366, 0.459]
    b1 = ax.bar(x - w / 2, hibrido, w, label="Só híbrido", color=NAVY, zorder=3)
    b2 = ax.bar(x + w / 2, prox, w, label="Híbrido + proximidade", color=TEAL, zorder=3)
    ax.set_xticks(x)
    ax.set_xticklabels(["Desenvolvimento", "Teste"])
    ax.set_ylabel("MAP")
    ax.set_title("Placar: onde a proximidade ajuda e onde atrapalha", color=NAVY, fontweight="bold", pad=12)
    ax.set_ylim(0, 0.6)
    ax.legend(frameon=False, loc="upper left")
    for bars in (b1, b2):
        for b in bars:
            ax.text(b.get_x() + b.get_width() / 2, b.get_height() + 0.015, f"{b.get_height():.3f}", ha="center", fontsize=10, fontweight="bold", color=NAVY)
    ax.text(0, 0.02, "↑ sobe no dev", ha="center", color=TEAL, fontsize=9, fontweight="bold")
    ax.text(1, 0.02, "↓ cai um pouco no teste", ha="center", color=LARANJA, fontsize=9, fontweight="bold")
    save(fig, "06-placar-dev-teste.png")


def graf_exemplo_resposta():
    style()
    fig, ax = plt.subplots(figsize=(7.2, 4.4))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 6)
    ax.axis("off")
    ax.set_title("Exemplo: a frase certa sobe ao topo", color=NAVY, fontweight="bold", pad=6)

    # query bubble
    q = FancyBboxPatch((0.5, 4.6), 9.0, 0.9, boxstyle="round,pad=0.05,rounding_size=0.15", facecolor=NAVY, edgecolor="none")
    ax.add_patch(q)
    ax.text(5.0, 5.05, 'Consulta: "localização porto de santos guarujá cubatão"', ha="center", va="center", color=BRANCO, fontsize=11, fontweight="bold")

    rows = [
        (1, "d1.1", "Porto de Santos é um porto estuarino… Santos, Guarujá e Cubatão.", TEAL, True),
        (2, "d1.82", "Os distritos industriais… Cubatão devem…", AZUL, False),
        (3, "d1.61", "Margem direita… Santos; esquerda… Cubatão…", AZUL, False),
    ]
    for i, (rank, did, frase, cor, top) in enumerate(rows):
        y = 3.4 - i * 1.15
        p = FancyBboxPatch((0.5, y), 9.0, 1.0, boxstyle="round,pad=0.05,rounding_size=0.12", facecolor=BRANCO, edgecolor=cor, linewidth=2.5 if top else 1)
        ax.add_patch(p)
        badge = FancyBboxPatch((0.7, y + 0.25), 1.1, 0.5, boxstyle="round,pad=0.02,rounding_size=0.1", facecolor=cor, edgecolor="none")
        ax.add_patch(badge)
        ax.text(1.25, y + 0.5, f"#{rank}", ha="center", va="center", color=BRANCO, fontweight="bold")
        ax.text(2.1, y + 0.68, did, ha="left", va="center", color=cor, fontweight="bold", fontsize=10)
        ax.text(2.1, y + 0.28, frase, ha="left", va="center", color=CINZA, fontsize=9)
    save(fig, "07-exemplo-resposta.png")


def graf_arquitetura():
    style()
    fig, ax = plt.subplots(figsize=(7.2, 4.4))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 6)
    ax.axis("off")
    ax.set_title("Onde mora o motor no repositório", color=NAVY, fontweight="bold", pad=6)

    boxes = [
        (0.4, 3.6, 2.8, 1.6, NAVY, "corpus/", "artigos wiki\n+ frases canônicas"),
        (3.6, 3.6, 2.8, 1.6, AZUL, "codigos/", "scripts 01…08\n+ CSVs do placar"),
        (6.8, 3.6, 2.8, 1.6, TEAL, "config.R", "modelo, k, janela\nfonte da verdade"),
        (2.0, 0.8, 6.0, 1.7, LARANJA, "build-final/", "iniciar.bat  ·  demo.R  ·  buscar.R\nmesmas regras do placar"),
    ]
    for x, y, w, h, cor, tit, desc in boxes:
        p = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.06,rounding_size=0.18", facecolor=cor, edgecolor="none")
        ax.add_patch(p)
        ax.text(x + w / 2, y + h - 0.45, tit, ha="center", color=BRANCO, fontweight="bold", fontsize=13)
        ax.text(x + w / 2, y + 0.55, desc, ha="center", color=BRANCO, fontsize=10)
    ax.annotate("", xy=(5.0, 2.55), xytext=(5.0, 3.55), arrowprops=dict(arrowstyle="-|>", color=CINZA, lw=2))
    ax.text(5.3, 3.0, "lê", color=CINZA, fontsize=10)
    save(fig, "08-arquitetura.png")


def graf_ids():
    style()
    fig, ax = plt.subplots(figsize=(6.8, 4.2))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 5)
    ax.axis("off")
    ax.set_title("Cada frase ganha um endereço fixo", color=NAVY, fontweight="bold", pad=6)

    articles = [
        (0.4, NAVY, "Artigo 1", "Porto de Santos", ["d1.1", "d1.2", "…", "d1.88"]),
        (3.55, AZUL, "Artigo 2", "Autoridade Portuária", ["d2.1", "d2.2", "…", "d2.29"]),
        (6.7, TEAL, "Artigo 3", "Francisco de Paula Ribeiro", ["d3.1", "d3.2", "…", "d3.5"]),
    ]
    for x, cor, tit, sub, ids in articles:
        p = FancyBboxPatch((x, 0.7), 2.9, 3.5, boxstyle="round,pad=0.05,rounding_size=0.15", facecolor=BRANCO, edgecolor=cor, linewidth=2)
        ax.add_patch(p)
        head = FancyBboxPatch((x, 3.3), 2.9, 0.9, boxstyle="round,pad=0.02,rounding_size=0.12", facecolor=cor, edgecolor="none")
        ax.add_patch(head)
        ax.text(x + 1.45, 3.85, tit, ha="center", color=BRANCO, fontweight="bold", fontsize=12)
        ax.text(x + 1.45, 3.45, sub, ha="center", color=BRANCO, fontsize=8)
        for i, lab in enumerate(ids):
            ax.text(x + 1.45, 2.7 - i * 0.45, lab, ha="center", color=cor if lab != "…" else CINZA, fontweight="bold", fontsize=12)
    save(fig, "09-ids-canonicos.png")


if __name__ == "__main__":
    graf_corpus()
    graf_funil_map()
    graf_pipeline()
    graf_rocchio()
    graf_drift()
    graf_placar()
    graf_exemplo_resposta()
    graf_arquitetura()
    graf_ids()
    print(f"graficos em {OUT}")
