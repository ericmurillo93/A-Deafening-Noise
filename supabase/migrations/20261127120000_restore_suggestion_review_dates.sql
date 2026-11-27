-- Keep review timestamps and persistent artwork together in the authenticated snapshot.
create or replace function public.get_my_archive_snapshot()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_set(data,'{profile}',coalesce(data->'profile','{}'::jsonb)||public.get_my_preferences())
    ||jsonb_build_object('dismissedSuggestions',public.get_my_dismissed_suggestions(),
      'artistImages',public.get_my_artist_images(),
      'suggestionReviewDates',jsonb_build_object(
        'dismissed',coalesce((select jsonb_object_agg(suggestion_key,created_at)
          from public.user_dismissed_suggestions where user_id=auth.uid()),'{}'::jsonb),
        'concerts',coalesce((select jsonb_object_agg(concert_id::text,created_at)
          from public.concert_participants where user_id=auth.uid() and status='confirmed' and visible_in_archive),'{}'::jsonb)))
  from (select public.get_app_data() data) archive;
$$;
revoke all on function public.get_my_archive_snapshot() from public,anon;
grant execute on function public.get_my_archive_snapshot() to authenticated;
