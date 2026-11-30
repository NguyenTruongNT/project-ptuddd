-- Đồng nhất với Dart String.trim: chặn cả tab/xuống dòng, NBSP và Unicode
-- whitespace ở API, không chỉ các dấu cách thông thường ở form.
create function private.ss_meeting_trim(p_text text)
returns text language sql immutable set search_path='' as $$
  select btrim(p_text,' '||chr(9)||chr(10)||chr(11)||chr(12)||chr(13)||chr(133)||chr(160)||chr(5760)||chr(8192)||chr(8193)||chr(8194)||chr(8195)||chr(8196)||chr(8197)||chr(8198)||chr(8199)||chr(8200)||chr(8201)||chr(8202)||chr(8232)||chr(8233)||chr(8239)||chr(8287)||chr(12288)||chr(65279));
$$;
create or replace function private.ss_normalize_meeting(p_details jsonb,p_courier boolean)
returns jsonb language plpgsql stable set search_path='' as $$
declare v_point jsonb; v_key text; v_result jsonb := '{}'::jsonb; v_note text;
begin
  if p_details is null or jsonb_typeof(p_details) <> 'object'
    or exists(select 1 from jsonb_object_keys(p_details) k where k not in ('pickup','dropoff','note'))
    or not (p_details ? 'pickup') or (p_courier <> (p_details ? 'dropoff')) then
    raise exception using errcode='22023',message='INVALID_INPUT';
  end if;
  foreach v_key in array case when p_courier then array['pickup','dropoff'] else array['pickup'] end loop
    v_point := p_details->v_key;
    if jsonb_typeof(v_point) <> 'object'
      or jsonb_typeof(v_point->'description') is distinct from 'string'
      or char_length(private.ss_meeting_trim(v_point->>'description')) not between 1 and 500
      or exists(select 1 from jsonb_object_keys(v_point) k where k not in ('description','latitude','longitude'))
      or (v_point ? 'latitude') <> (v_point ? 'longitude') then
      raise exception using errcode='22023',message='INVALID_INPUT';
    end if;
    if v_point ? 'latitude' then
      if jsonb_typeof(v_point->'latitude') is distinct from 'number'
        or jsonb_typeof(v_point->'longitude') is distinct from 'number' then
        raise exception using errcode='22023',message='INVALID_INPUT';
      end if;
      if (v_point->>'latitude')::numeric not between -90 and 90
        or (v_point->>'longitude')::numeric not between -180 and 180 then
        raise exception using errcode='22023',message='INVALID_INPUT';
      end if;
    end if;
    v_result := v_result || jsonb_build_object(v_key,
      v_point || jsonb_build_object('description',private.ss_meeting_trim(v_point->>'description')));
  end loop;
  if p_details ? 'note' then
    if jsonb_typeof(p_details->'note') is distinct from 'string' or char_length(private.ss_meeting_trim(p_details->>'note'))>500 then
      raise exception using errcode='22023',message='INVALID_INPUT';
    end if;
    v_note := nullif(private.ss_meeting_trim(p_details->>'note'),'');
    if v_note is not null then v_result := v_result || jsonb_build_object('note',v_note); end if;
  end if;
  return v_result;
end $$;
revoke all on function private.ss_meeting_trim(text) from public,anon,authenticated;
