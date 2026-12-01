const UsuarioModel = require("../models/usuario.model");

// Arquivos que o frontend disponibiliza para escolha.
const avataresPermitidos = [
    "avatar1.png",
    "avatar2.png",
    "avatar3.png",
    "avatar4.png",
    "avatar5.png",
    "avatar6.png",
    "avatar7.png",
    "avatar8.png"
];

const atualizarPerfil = async (req, res) => {
    const { nome, avatar } = req.body ?? {};

    // O limite de 50 caracteres acompanha a tela atual de perfil.
    if (
        typeof nome !== "string" ||
        nome.trim().length === 0 ||
        Array.from(nome.trim()).length > 50
    ) {
        return res.status(400).json({
            erro: {
                codigo: "NOME_INVALIDO",
                mensagem: "Informe um nome com 1 a 50 caracteres."
            }
        });
    }

    // null representa um perfil sem avatar selecionado.
    if (avatar !== null && !avataresPermitidos.includes(avatar)) {
        return res.status(400).json({
            erro: {
                codigo: "AVATAR_INVALIDO",
                mensagem: "Selecione um dos avatares disponíveis ou informe null."
            }
        });
    }

    try {
        const nomeFormatado = nome.trim();

        // O aluno atualizado é identificado pelo token.
        const linhasEncontradas = await UsuarioModel.atualizarPerfil(
            req.usuario.id,
            nomeFormatado,
            avatar
        );

        if (linhasEncontradas === 0) {
            return res.status(404).json({
                erro: {
                    codigo: "USUARIO_NAO_ENCONTRADO",
                    mensagem: "Usuário não encontrado."
                }
            });
        }

        return res.status(200).json({
            nome: nomeFormatado,
            avatar
        });
    } catch (erro) {
        console.error("Erro ao atualizar perfil:", erro.message);

        return res.status(500).json({
            erro: {
                codigo: "ERRO_INTERNO",
                mensagem: "Não foi possível atualizar o perfil."
            }
        });
    }
};

module.exports = {
    atualizarPerfil
};