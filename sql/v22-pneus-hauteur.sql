-- ASDJ - Tools, version 22 : hauteur du véhicule et taille des pneus (texte libre, modifiables par tous). Peut être relancé sans danger.
begin;
alter table public.machines add column if not exists hauteur text;
alter table public.machines add column if not exists pneus text;
create or replace function public.maj_champ(p_id text, p_champ text, p_valeur text, p_ts timestamptz)
returns public.machines
language plpgsql security definer set search_path = '' as $$
begin
  if not public.acces_ok() then raise exception 'acces coupe'; end if;
  if p_champ not in ('modele','famille','equipe','affectation','statut','lieu','reparateur','depuis','controle','motif','notes','actif',
                     'depose_par','depose_le','recupere_par','recupere_le','photo','pret_a','pret_le',
                     'plaque','type_vehicule','km','km_le','ct_le','ct_mois','pol_le','pol_mois','rev_le','rev_km','rev_mois','probleme_type',
                     'ct_avant','pol_avant','rev_avant','mise_circulation',
                     'rev_mode','rev_cible_km','rev_rdv','rev_garage','rev_choix',
                     'ct_rdv','ct_lieu','pol_rdv','pol_lieu','hauteur','pneus') then
    raise exception 'champ interdit: %', p_champ;
  end if;
  if p_champ in ('famille', 'actif', 'plaque', 'type_vehicule', 'ct_mois', 'pol_mois', 'rev_mois') and not public.est_chef() then
    raise exception 'reserve aux chefs: %', p_champ;
  end if;
  return public._ecrire(p_id, p_champ, p_valeur, p_ts, null);
end $$;
revoke all on function public.maj_champ(text, text, text, timestamptz) from public, anon;
grant execute on function public.maj_champ(text, text, text, timestamptz) to authenticated;

commit;
notify pgrst, 'reload schema';
select 'version 22 en place' as resultat;
