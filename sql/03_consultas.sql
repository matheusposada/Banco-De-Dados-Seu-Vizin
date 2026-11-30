-- consultas Q1 a Q7 (filtros e agregações)

-- FILTROS (WHERE, LIKE, IN, BETWEEN) E ORDENACAO

-- Q1
-- Pergunta de negocio: quais farmacias e mercados o app mostra, em ordem
-- alfabetica?
SELECT nome, categoria
FROM estabelecimento
WHERE categoria IN ('farmacia', 'mercado')
ORDER BY nome;

-- Q2
-- Pergunta de negocio: quais avaliacoes de seguranca tem nota baixa
-- (entre 0,5 e 2,5) e citam assalto no motivo?
SELECT id_avaliacao, id_bairro, nota, motivo
FROM avaliacao
WHERE topico = 'seguranca'
  AND nota BETWEEN 0.5 AND 2.5
  AND motivo LIKE '%assalto%';

-- Q3
-- Pergunta de negocio: quais imoveis para alugar custam de R$ 1.500 a
-- R$ 3.000, do mais barato ao mais caro?
SELECT id_imovel, tipo, area_m2, preco
FROM imovel
WHERE finalidade = 'aluguel'
  AND preco BETWEEN 1500 AND 3000
ORDER BY preco ASC;


-- AGREGACAO, GROUP BY E HAVING

-- Q4
-- Pergunta de negocio: qual a nota media de cada bairro avaliado?
SELECT b.nome AS bairro,
       COUNT(a.id_avaliacao) AS qtd_avaliacoes,
       ROUND(AVG(a.nota), 2) AS nota_media
FROM avaliacao a
JOIN bairro b ON b.id_bairro = a.id_bairro
GROUP BY b.id_bairro, b.nome
ORDER BY nota_media DESC;

-- Q5
-- Pergunta de negocio: quantas avaliacoes existem em cada topico?
SELECT topico, COUNT(*) AS qtd_avaliacoes
FROM avaliacao
GROUP BY topico
ORDER BY qtd_avaliacoes DESC;

-- Q6
-- Pergunta de negocio: quais bairros tem 3 ou mais avaliacoes e nota
-- media de pelo menos 4?
SELECT b.nome AS bairro,
       COUNT(a.id_avaliacao) AS qtd_avaliacoes,
       ROUND(AVG(a.nota), 2) AS nota_media
FROM avaliacao a
JOIN bairro b ON b.id_bairro = a.id_bairro
GROUP BY b.id_bairro, b.nome
HAVING COUNT(a.id_avaliacao) >= 3
   AND AVG(a.nota) >= 4;

-- Q7
-- Pergunta de negocio: qual o preco medio, minimo e maximo dos imoveis
-- em cada bairro, separado por finalidade (aluguel ou venda)?
SELECT b.nome AS bairro,
       i.finalidade,
       COUNT(*) AS qtd_imoveis,
       ROUND(AVG(i.preco), 2) AS preco_medio,
       MIN(i.preco) AS preco_minimo,
       MAX(i.preco) AS preco_maximo
FROM imovel i
JOIN bairro b ON b.id_bairro = i.id_bairro
GROUP BY b.id_bairro, b.nome, i.finalidade
ORDER BY b.nome, i.finalidade;


-- consultas Q8 a Q12 (junções) - Vitor --


-- Q8
-- Pergunta de negocio: quem avaliou o que? Lista cada avaliacao com o
-- nome do morador, o bairro, o topico, a nota e a data.
-- Tecnica: INNER JOIN entre 3 tabelas (usuario, avaliacao, bairro).
SELECT u.nome AS usuario,
       b.nome AS bairro,
       a.topico,
       a.nota,
       a.data
FROM avaliacao a
INNER JOIN usuario u ON u.id_usuario = a.id_usuario
INNER JOIN bairro  b ON b.id_bairro  = a.id_bairro
ORDER BY b.nome, a.data;

-- Q9
-- Pergunta de negocio: quais bairros ainda nao receberam nenhuma
-- avaliacao (e, por isso, nao tem nota para exibir no app)?
-- Tecnica: LEFT JOIN; as linhas sem correspondencia em avaliacao
-- aparecem com NULL, e o WHERE IS NULL deixa so elas.
SELECT b.nome AS bairro,
       c.nome AS cidade
FROM bairro b
INNER JOIN cidade c ON c.id_cidade = b.id_cidade
LEFT JOIN avaliacao a ON a.id_bairro = b.id_bairro
WHERE a.id_avaliacao IS NULL
ORDER BY c.nome, b.nome;

-- Q10
-- Pergunta de negocio: como fica a lista de imoveis anunciados, com
-- bairro, cidade e imobiliaria responsavel?
-- Tecnica: JOIN entre 4 tabelas (imovel, bairro, cidade, imobiliaria).
-- Observacao: imobiliaria e opcional (regra 11), entao usa LEFT JOIN;
-- com INNER JOIN os imoveis sem imobiliaria sumiriam do resultado.
SELECT i.id_imovel,
       i.tipo,
       i.finalidade,
       i.preco,
       b.nome AS bairro,
       c.nome AS cidade,
       COALESCE(im.nome, 'Sem imobiliaria') AS imobiliaria
FROM imovel i
INNER JOIN bairro b ON b.id_bairro = i.id_bairro
INNER JOIN cidade c ON c.id_cidade = b.id_cidade
LEFT JOIN imobiliaria im ON im.id_imobiliaria = i.id_imobiliaria
ORDER BY c.nome, b.nome, i.id_imovel;

-- Q11
-- Pergunta de negocio: quantos imoveis cada imobiliaria anuncia,
-- incluindo as que ainda nao tem nenhum?
-- Tecnica: LEFT JOIN + COUNT + GROUP BY. O COUNT(i.id_imovel) conta so
-- as linhas com imovel; COUNT(*) contaria 1 para quem nao tem nenhum.
SELECT im.id_imobiliaria,
       im.nome AS imobiliaria,
       COUNT(i.id_imovel) AS qtd_imoveis
FROM imobiliaria im
LEFT JOIN imovel i ON i.id_imobiliaria = im.id_imobiliaria
GROUP BY im.id_imobiliaria, im.nome
ORDER BY qtd_imoveis DESC, im.nome;

-- Q12
-- Pergunta de negocio: quantos estabelecimentos (mercados, farmacias,
-- escolas e transporte) cada bairro tem, com a cidade a que pertence?
-- Tecnica: INNER JOIN entre 3 tabelas (estabelecimento, bairro, cidade)
-- com GROUP BY. So aparecem bairros que tem ao menos um estabelecimento.
SELECT c.nome AS cidade,
       b.nome AS bairro,
       COUNT(e.id_estabelecimento) AS qtd_estabelecimentos
FROM estabelecimento e
INNER JOIN bairro b ON b.id_bairro = e.id_bairro
INNER JOIN cidade c ON c.id_cidade = b.id_cidade
GROUP BY c.id_cidade, c.nome, b.id_bairro, b.nome
ORDER BY c.nome, qtd_estabelecimentos DESC, b.nome;


-- consultas Q13 a Q17, views V1 e V2 e indice - Autor: Raul -- 



-- SUBCONSULTAS --


-- Q13
-- Pergunta de negocio: quais imoveis para alugar custam mais do que a
-- media dos alugueis anunciados?
SELECT id_imovel, tipo, area_m2, preco
FROM imovel
WHERE finalidade = 'aluguel'
  AND preco > (SELECT AVG(preco)
               FROM imovel
               WHERE finalidade = 'aluguel')
ORDER BY preco DESC;

-- Q14
-- Pergunta de negocio: quais bairros tem algum estabelecimento de
-- transporte cadastrado?
SELECT nome AS bairro
FROM bairro
WHERE id_bairro IN (SELECT id_bairro
                    FROM estabelecimento
                    WHERE categoria = 'transporte')
ORDER BY nome;

-- Q15
-- Pergunta de negocio: quais avaliacoes ficaram abaixo da nota media do
-- proprio bairro?
-- Observacao: subconsulta correlacionada (usa o id_bairro da linha de
-- fora).
SELECT a.id_avaliacao, b.nome AS bairro, a.topico, a.nota
FROM avaliacao a
JOIN bairro b ON b.id_bairro = a.id_bairro
WHERE a.nota < (SELECT AVG(a2.nota)
                FROM avaliacao a2
                WHERE a2.id_bairro = a.id_bairro)
ORDER BY b.nome, a.nota;

-- ---------------------------------------------------------------------
-- UNION / DISTINCT
-- ---------------------------------------------------------------------

-- Q16
-- Pergunta de negocio: quais bairros tem alguma oferta para quem procura
-- onde morar (imovel anunciado ou estabelecimento cadastrado)?
-- Observacao: UNION (sem ALL) remove duplicados; um bairro que tem imovel
-- e estabelecimento aparece uma unica vez.
SELECT b.nome AS bairro
FROM bairro b
JOIN imovel i ON i.id_bairro = b.id_bairro
UNION
SELECT b.nome
FROM bairro b
JOIN estabelecimento e ON e.id_bairro = b.id_bairro
ORDER BY bairro;

-- ---------------------------------------------------------------------
-- CASE WHEN, FUNCOES DE DATA E DE TEXTO
-- ---------------------------------------------------------------------

-- Q17
-- Pergunta de negocio: como fica a lista de avaliacoes com motivo, com o
-- morador em maiusculas, o mes da avaliacao, a classificacao da nota
-- (positiva, neutra ou negativa) e o inicio do motivo?
-- Observacao: 2,5 e o limite da regra 7 (abaixo disso exige motivo).
-- Funcoes usadas: UPPER, SUBSTR (texto) e strftime (data).
SELECT UPPER(u.nome) AS morador,
       b.nome AS bairro,
       strftime('%m/%Y', a.data) AS mes_ano,
       CASE
         WHEN a.nota >= 4   THEN 'positiva'
         WHEN a.nota >= 2.5 THEN 'neutra'
         ELSE 'negativa'
       END AS classificacao,
       SUBSTR(a.motivo, 1, 30) AS inicio_motivo
FROM avaliacao a
JOIN usuario u ON u.id_usuario = a.id_usuario
JOIN bairro b ON b.id_bairro = a.id_bairro
WHERE a.motivo IS NOT NULL
ORDER BY a.data;

-- ---------------------------------------------------------------------
-- VIEWS
-- ---------------------------------------------------------------------

-- V1
-- Pergunta de negocio: qual a nota media que o app exibe para cada
-- bairro? (a nota media e atributo derivado, nao fica armazenada)
-- Observacao: regra 8, so aparece bairro com pelo menos 3 avaliacoes.
CREATE VIEW vw_nota_bairro AS
SELECT b.id_bairro,
       b.nome AS bairro,
       c.nome AS cidade,
       COUNT(a.id_avaliacao) AS qtd_avaliacoes,
       ROUND(AVG(a.nota), 2) AS nota_media
FROM avaliacao a
JOIN bairro b ON b.id_bairro = a.id_bairro
JOIN cidade c ON c.id_cidade = b.id_cidade
GROUP BY b.id_bairro, b.nome, c.nome
HAVING COUNT(a.id_avaliacao) >= 3;

-- Uso da V1
SELECT bairro, cidade, qtd_avaliacoes, nota_media
FROM vw_nota_bairro
ORDER BY nota_media DESC;

-- V2
-- Pergunta de negocio: qual o preco por m2 de cada imovel anunciado?
-- (o preco por m2 e atributo derivado, nao fica armazenado)
CREATE VIEW vw_imovel_preco_m2 AS
SELECT i.id_imovel,
       b.nome AS bairro,
       i.tipo,
       i.finalidade,
       i.area_m2,
       i.preco,
       ROUND(i.preco / i.area_m2, 2) AS preco_por_m2
FROM imovel i
JOIN bairro b ON b.id_bairro = i.id_bairro;

-- Uso da V2: imoveis a venda, do mais caro ao mais barato por m2
SELECT id_imovel, bairro, tipo, area_m2, preco, preco_por_m2
FROM vw_imovel_preco_m2
WHERE finalidade = 'venda'
ORDER BY preco_por_m2 DESC;

-- ---------------------------------------------------------------------
-- INDICE (aprofundamento)
-- ---------------------------------------------------------------------

-- Justificativa: as consultas por bairro sao as mais comuns do app (nota
-- media, avaliacoes de um bairro). O indice automatico do UNIQUE
-- (id_usuario, id_bairro, topico) comeca por id_usuario e nao ajuda a
-- buscar so por id_bairro; o indice novo evita varrer a tabela inteira.

-- Plano ANTES do indice
-- Resultado: SCAN avaliacao
EXPLAIN QUERY PLAN
SELECT AVG(nota) FROM avaliacao WHERE id_bairro = 1;

CREATE INDEX idx_avaliacao_id_bairro ON avaliacao (id_bairro);

-- Plano DEPOIS do indice
-- Resultado: SEARCH avaliacao USING INDEX idx_avaliacao_id_bairro (id_bairro=?)
EXPLAIN QUERY PLAN
SELECT AVG(nota) FROM avaliacao WHERE id_bairro = 1;