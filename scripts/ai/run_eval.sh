#!/bin/zsh
# Chạy bộ câu thử của trợ lý trên Dev, tổ chức "Đất". Hỏi email và mật khẩu, không lưu lại.
#   zsh scripts/ai/run_eval.sh
set -e
cd "${0:A:h}/../.."

if ! { : < /dev/tty } 2>/dev/null; then
  print -u2 "Hãy chạy trong cửa sổ Terminal (không chạy bằng ! trong Claude Code)."
  exit 1
fi

exec {tty}<>/dev/tty
saved_tty=$(stty -g <&$tty)
trap 'stty $saved_tty <&$tty' EXIT
trap 'exit 130' INT TERM

# Đọc mật khẩu vào $secret, mỗi ký tự hiện một dấu *; Enter xong thì thay bằng "đã nhập".
read_secret() { # read_secret <lời nhắc>
  local ch
  secret=
  print -nu $tty -- "$1: "
  stty -echo -icanon min 1 time 0 <&$tty
  while read -r -u $tty -k 1 ch; do
    case $ch in
      $'\n'|$'\r') [[ -n $secret ]] && break ;;
      $'\x7f'|$'\b') if [[ -n $secret ]]; then secret=${secret%?}; print -nu $tty -- $'\b \b'; fi ;;
      *) secret+=$ch; print -nu $tty -- '*' ;;
    esac
  done
  stty $saved_tty <&$tty
  print -u $tty -- $'\r\e[2K'"$1: đã nhập"
}

# Thoát 0 = đúng, 1 = sai email / mật khẩu, 2 = lỗi khác.
check_login() {
  CHECK_EMAIL=$1 CHECK_PASSWORD=$2 deno eval '
    const e = (k) => Deno.env.get(k)
    try {
      const r = await fetch(`${e("SUPABASE_URL")}/auth/v1/token?grant_type=password`, {
        method: "POST",
        headers: { apikey: e("SUPABASE_ANON_KEY"), "Content-Type": "application/json" },
        body: JSON.stringify({ email: e("CHECK_EMAIL"), password: e("CHECK_PASSWORD") }),
      })
      if (!r.ok && r.status !== 400) console.error(`Máy chủ báo lỗi ${r.status}`)
      Deno.exit(r.ok ? 0 : r.status === 400 ? 1 : 2)
    } catch (err) {
      console.error(`Không gọi được máy chủ: ${err.message}`)
      Deno.exit(2)
    }'
}

ask_account() { # ask_account <OWNER|CASHIER> <Chủ|Nhân viên>
  local email= typed code
  while true; do
    print -nu $tty -- "Email $2${email:+ (Enter để giữ $email)}: "
    read -r -u $tty typed
    email=${typed:-$email}
    [[ -z $email ]] && continue
    read_secret "Mật khẩu $2"
    code=0; check_login "$email" "$secret" || code=$?
    if (( code == 0 )); then
      print -u $tty -- "  Đăng nhập $2 được."
      export "AI_EVAL_$1_EMAIL=$email" "AI_EVAL_$1_PASSWORD=$secret"
      secret=
      return
    fi
    (( code == 1 )) || exit 1
    print -u $tty -- "  Sai email hoặc mật khẩu, nhập lại."
    if [[ $secret == *[^[:ascii:]]* ]]; then
      print -u $tty -- "  Mật khẩu vừa gõ có chữ có dấu: hãy tắt bộ gõ tiếng Việt."
    elif [[ $secret == *[[:cntrl:]]* ]]; then
      print -u $tty -- "  Có phím không nhận được: hãy gõ số ở hàng phím trên, đừng dùng bàn phím số."
    fi
  done
}

set -a; source apps/erp/.env; set +a
if [[ $SUPABASE_CONNECTION_URL != *pzlsjedtsntkarkivhve* ]]; then
  print -u2 "apps/erp/.env không trỏ tới Dev, dừng lại."
  exit 1
fi

export SUPABASE_URL="$SUPABASE_CONNECTION_URL"
export AI_EVAL_TENANT_ID=bdfd60eb-0417-4321-b49d-ac3b596b9181
export AI_EVAL_MA_DON=DH202612210004
export AI_EVAL_SAN_PHAM_A="Vòng cổ"
ask_account OWNER "Chủ"
ask_account CASHIER "Nhân viên"

deno run --allow-env --allow-net --allow-read scripts/ai/run_eval.ts "$@"
