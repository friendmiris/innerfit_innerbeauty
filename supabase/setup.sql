-- 이너핏 사이트용 Supabase 설정 (rolling-paper 프로젝트에 이미 적용됨, 기록용)
-- 표는 모두 innerfit_ 로 시작하고, 브라우저(anon)는 표를 직접 읽을 수 없습니다.
-- 신청서 제출, 사이트 글 읽기, 로그인만 함수(RPC)로 열려 있습니다.
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.innerfit_applications (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  name text not null, phone text not null, plan text,
  programs text[] not null default '{}', pc text, way text, wish_date text, memo text,
  status text not null default '신규'
);
create table if not exists public.innerfit_site (key text primary key, data jsonb not null, updated_at timestamptz not null default now());
create table if not exists public.innerfit_admin (id int primary key default 1 check (id = 1), pw_hash text not null);
create table if not exists public.innerfit_sessions (token_hash text primary key, expires_at timestamptz not null);
create table if not exists public.innerfit_attempts (id bigserial primary key, at timestamptz not null default now(), ok boolean not null);

alter table public.innerfit_applications enable row level security;
alter table public.innerfit_site enable row level security;
alter table public.innerfit_admin enable row level security;
alter table public.innerfit_sessions enable row level security;
alter table public.innerfit_attempts enable row level security;
revoke all on public.innerfit_applications, public.innerfit_site, public.innerfit_admin, public.innerfit_sessions, public.innerfit_attempts from anon, authenticated;

-- 함수 본문(innerfit_chk, innerfit_submit, innerfit_site_get, innerfit_login, innerfit_logout,
-- innerfit_apps, innerfit_set_status, innerfit_site_set, innerfit_change_pw)은 Supabase 프로젝트의
-- 마이그레이션 "innerfit_site_setup"에 들어 있습니다. 비밀번호는 bcrypt 해시로만 저장됩니다.
-- 최초 비밀번호 지정 예: insert into public.innerfit_admin(id,pw_hash) values (1, extensions.crypt('새비밀번호', extensions.gen_salt('bf')));

-- 최고관리자(홈페이지 글/푸터 수정 전용): innerfit_admin id=2 에 별도 비밀번호 해시 저장,
-- innerfit_sessions.is_super, innerfit_login_super / innerfit_is_super / innerfit_change_super_pw,
-- innerfit_site_set 은 is_super 세션만 허용. (마이그레이션 "innerfit_super_admin")
