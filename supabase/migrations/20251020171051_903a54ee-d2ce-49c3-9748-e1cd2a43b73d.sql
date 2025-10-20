-- Adicionar coluna score_tiers à tabela forms
ALTER TABLE public.forms 
ADD COLUMN IF NOT EXISTS score_tiers jsonb DEFAULT NULL;

-- Adicionar comentário na coluna
COMMENT ON COLUMN public.forms.score_tiers IS 'Sistema de qualificação multi-nível com múltiplas faixas de pontuação';