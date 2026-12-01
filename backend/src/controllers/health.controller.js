const verificarStatus = (req, res) => {
    return res.status(200).json({
        status: "online",
        mensagem: "API do Quiz Integrador funcionando!"
    });
};

module.exports = {
    verificarStatus
};