(async function carregarAvaliacoesDoPerfil() {
    const lista = document.getElementById("avaliacoesMembroLista");
    if (!lista || !Number.isInteger(Number(window.perfilId))) return;

    function criarElemento(tag, classe, texto) {
        const elemento = document.createElement(tag);
        if (classe) elemento.className = classe;
        if (texto !== undefined && texto !== null) elemento.textContent = texto;
        return elemento;
    }

    const rotulosResultado = {
        POSITIVA: "Positiva",
        NEUTRA: "Neutra",
        NEGATIVA: "Negativa"
    };

    try {
        const url = `avaliacoes_perfil_api.jsp?pessoa=${encodeURIComponent(window.perfilId)}`;
        const resposta = await fetch(url, { cache: "no-store" });
        const dados = await resposta.json();
        if (!resposta.ok || !dados.ok) {
            throw new Error(dados.mensagem || "Não foi possível carregar as avaliações.");
        }

        lista.replaceChildren();
        if (!dados.avaliacoes || dados.avaliacoes.length === 0) {
            lista.appendChild(criarElemento("p", "text-muted mb-0", "Este membro ainda não possui avaliações registradas."));
            return;
        }

        dados.avaliacoes.forEach(avaliacao => {
            const cartao = criarElemento("article", "border rounded-3 p-3 mb-3");
            const cabecalho = criarElemento("div", "d-flex justify-content-between align-items-start flex-wrap gap-2 mb-2");
            const titulo = criarElemento("h5", "mb-0", avaliacao.ciclo || "Avaliação");
            const meta = criarElemento("div", "d-flex align-items-center flex-wrap gap-2");
            meta.appendChild(criarElemento("span", "text-muted small", avaliacao.data || "Data não informada"));

            if (avaliacao.grupo) meta.appendChild(criarElemento("span", "badge text-bg-light", avaliacao.grupo));
            const resultado = rotulosResultado[avaliacao.resultado] || avaliacao.resultado || "Sem resultado";
            const classeBadge = avaliacao.resultado === "POSITIVA" ? "text-bg-success" :
                avaliacao.resultado === "NEGATIVA" ? "text-bg-danger" : "text-bg-secondary";
            meta.appendChild(criarElemento("span", `badge ${classeBadge}`, resultado));
            cabecalho.append(titulo, meta);
            cartao.appendChild(cabecalho);
            cartao.appendChild(criarElemento("p", "mb-2", avaliacao.texto || "Sem descrição."));

            if (avaliacao.acao) {
                const acao = criarElemento("div", "bg-light rounded p-2 mt-2");
                acao.appendChild(criarElemento("strong", "d-block", "Plano de ação"));
                acao.appendChild(criarElemento("div", "", avaliacao.acao));
                if (avaliacao.responsavel) acao.appendChild(criarElemento("small", "text-muted d-block mt-1", `Responsável: ${avaliacao.responsavel}`));
                if (avaliacao.status) acao.appendChild(criarElemento("small", "text-muted d-block", `Situação: ${avaliacao.status === "CONCLUIDA" ? "Concluída" : "Pendente"}`));
                cartao.appendChild(acao);
            }

            lista.appendChild(cartao);
        });
    } catch (erro) {
        lista.replaceChildren(criarElemento("p", "text-danger mb-0", erro.message || "Não foi possível carregar as avaliações."));
    }
})();
