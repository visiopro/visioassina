-- Troca a CONTRATADA dos modelos da VisioPro: sai a Inovare Móveis e Decorações LTDA
-- (CNPJ 35.969.774/0001-00) e entra a VisioPro Tecnologia LTDA (CNPJ 70.622.925/0001-50),
-- ativa na Sefaz-BA desde 14/12/2026 (IE 255.746.128) e inscrita na Prefeitura de
-- Vitória da Conquista (IM 1955766).
--
-- Só troca os textos que dizem "VisioPro Tecnologia" com o CNPJ antigo, então os modelos
-- da Marcenaria Promax e da ISPLAM (que continuam na Inovare) não são tocados.
-- Contratos já enviados, visualizados ou assinados ficam como estão: o texto deles é a
-- cópia do modelo no momento do envio e não deve mudar depois. Só os rascunhos são atualizados.
-- Pode rodar mais de uma vez sem efeito colateral.

create or replace function pg_temp.contratada_nova(t text) returns text language sql immutable as $$
  -- 1º e 2º: textos antigos (Inovare) viram o texto da VisioPro Tecnologia LTDA.
  -- 3º: acrescenta as inscrições estadual e municipal depois do CNPJ novo, inclusive nos
  --     modelos criados a partir do texto padrão de 14/12/2026, que ainda não as tinha.
  select replace(
           replace(
             replace(
               t,
               'VISIOPRO TECNOLOGIA — Inovare Móveis e Decorações LTDA, CNPJ nº 35.969.774/0001-00, com sede na Rua Radial Norte A, nº 12, Bairro Ayrton Senna, Vitória da Conquista – BA, CEP 45.057-220, representada por Antonio Carlos Abade',
               'VISIOPRO TECNOLOGIA LTDA, CNPJ nº 70.622.925/0001-50, com sede na Rua Radial Norte A, nº 12, Quadra 08, Lote 12, Bairro Ayrton Senna, Vitória da Conquista – BA, CEP 45.057-220, representada por Antônio Carlos Abade Barbosa'
             ),
             'CONTRATADA: VisioPro Tecnologia, CNPJ 35.969.774/0001-00.',
             'CONTRATADA: VISIOPRO TECNOLOGIA LTDA, CNPJ nº 70.622.925/0001-50, com sede na Rua Radial Norte A, nº 12, Quadra 08, Lote 12, Bairro Ayrton Senna, Vitória da Conquista – BA, CEP 45.057-220, representada por Antônio Carlos Abade Barbosa.'
           ),
           'CNPJ nº 70.622.925/0001-50, com sede',
           'CNPJ nº 70.622.925/0001-50, Inscrição Estadual nº 255.746.128, Inscrição Municipal nº 1955766, com sede'
         )
$$;

update modelos
   set corpo = pg_temp.contratada_nova(corpo)
 where corpo <> pg_temp.contratada_nova(corpo);

update contratos
   set corpo = pg_temp.contratada_nova(corpo)
 where status = 'rascunho'
   and corpo <> pg_temp.contratada_nova(corpo);

-- Conferência: deve voltar vazio. Se aparecer algum modelo da VisioPro com o CNPJ antigo,
-- é porque o texto dele foi escrito de outro jeito e precisa ser corrigido na tela de Modelos.
-- select id, nome, marca from modelos
--  where corpo like '%35.969.774%' and marca ilike '%visiopro%';
