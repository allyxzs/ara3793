# Astronomy Cycles Rhythm & Rest Estimator (ARA 3793) - estimates rhythm over astronomy cycles: active and rest totals, active share of the day and an effort score from your own hours
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:37930.
require "http/server"
require "json"

module Ara3793
  VERSION         = "0.1.0"
  PORT            = 37930
  NAME_EN         = "Astronomy Cycles Rhythm & Rest Estimator"
  NAME_PT         = "Ciclos astronômicos · Estimador de ritmo e descanso"
  NAME_ES         = "Ciclos astronómicos · Estimador de ritmo y descanso"
  DEFAULTS        = [6.0, 90.0, 8.0, 5.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure calculation core. Inputs a..d and a mode/variant index (0..4);
  # returns the four headline figures shown in the UI, CLI and API.
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    [a * b * f, c * b, a / 24.0 * 100.0, (a * d + b) * f]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64)) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara3793"
        json.field "name", NAME_EN
        json.field "inputs", DEFAULTS
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  # Deterministic SVG bar chart of the headline figure across the 5 variants.
  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[0] }
    max = values.max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{sprintf("%.1f", 220 - h)}" width="70" height="#{sprintf("%.1f", h)}" rx="8" fill="#c084fc"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 3793 - headline figure by variant</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Astronomy Cycles Rhythm & Rest Estimator · ARA 3793</title><style>
:root{--acc:#c084fc;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#c084fc33,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
.wrap{display:flex;flex-direction:column;gap:18px}header{border-radius:999px;padding:18px 28px}.stats{grid-template-columns:repeat(4,1fr)}@media(max-width:760px){.stats{grid-template-columns:repeat(2,1fr)}header{border-radius:28px}}
</style></head><body><div class="wrap">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="astro"><circle cx="60" cy="60" r="18" fill="#c084fc"/><ellipse cx="60" cy="60" rx="50" ry="20" fill="none" stroke="#c084fc" stroke-width="6" transform="rotate(-24 60 60)"/><circle cx="102" cy="38" r="8" fill="#c084fc" opacity=".8"/></svg></div><span class="pill">ARA 3793 · CRYSTAL</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<section class="panel"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="6.0"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="90.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="8.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="5.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>
<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</div><footer>ARA 3793 · Astronomy Cycles · 127.0.0.1:37930</footer>
<script>
var I18N={"en": {"tag": "estimates rhythm over astronomy cycles: active and rest totals, active share of the day and an effort score from your own hours", "calc": "Calculate", "variant": "Mode / variant", "result": "Result", "notes": "Time notes", "local": "Local-first · no account · nothing leaves this machine", "api": "API on this port", "demo": "Deterministic demo", "name": "Astronomy Cycles Rhythm & Rest Estimator", "in0": "Active hours per day", "out0": "Active hours total", "in1": "Days", "out1": "Rest hours total", "in2": "Rest hours per day", "out2": "Active share of day (%)", "in3": "Intensity (1-10)", "out3": "Effort score", "var0": "Light rhythm", "var1": "Standard", "var2": "Intense stretch", "var3": "Marathon pace", "var4": "Recovery", "note0": "Active plus rest rarely sums to 24: the remainder is meals, transit and life.", "note1": "Rest total is the number to protect first when a schedule gets tight.", "note2": "Effort score is a planning estimate, not a medical measure.", "note3": "Sleep cycles average about 90 minutes, with wide personal variation."}, "pt": {"tag": "estima o ritmo em ciclos astronômicos: totais de atividade e descanso, parcela ativa do dia e índice de esforço a partir das suas horas", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de tempo", "local": "Local e privado · sem conta · nada sai desta máquina", "api": "API nesta porta", "demo": "Demo determinística", "name": "Ciclos astronômicos · Estimador de ritmo e descanso", "in0": "Horas ativas por dia", "out0": "Horas ativas totais", "in1": "Dias", "out1": "Horas de descanso totais", "in2": "Horas de descanso por dia", "out2": "Parcela ativa do dia (%)", "in3": "Intensidade (1-10)", "out3": "Índice de esforço", "var0": "Ritmo leve", "var1": "Padrão", "var2": "Trecho intenso", "var3": "Ritmo maratona", "var4": "Recuperação", "note0": "Ativo mais descanso raramente soma 24: o resto é refeição, deslocamento e vida.", "note1": "O total de descanso é o número a proteger primeiro quando a agenda aperta.", "note2": "Índice de esforço é estimativa de planejamento, não medida médica.", "note3": "Ciclos de sono duram em média uns 90 minutos, com variação pessoal ampla."}, "es": {"tag": "estima el ritmo en ciclos astronómicos: totales de actividad y descanso, parte activa del día e índice de esfuerzo desde tus horas", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de tiempo", "local": "Local y privado · sin cuenta · nada sale de esta máquina", "api": "API en este puerto", "demo": "Demo determinista", "name": "Ciclos astronómicos · Estimador de ritmo y descanso", "in0": "Horas activas por día", "out0": "Horas activas totales", "in1": "Días", "out1": "Horas de descanso totales", "in2": "Horas de descanso por día", "out2": "Parte activa del día (%)", "in3": "Intensidad (1-10)", "out3": "Índice de esfuerzo", "var0": "Ritmo leve", "var1": "Estándar", "var2": "Tramo intenso", "var3": "Ritmo maratón", "var4": "Recuperación", "note0": "Activo más descanso rara vez suma 24: el resto es comida, traslado y vida.", "note1": "El total de descanso es el número a proteger primero cuando la agenda aprieta.", "note2": "El índice de esfuerzo es una estimación de planificación, no una medida médica.", "note3": "Los ciclos de sueño duran en promedio unos 90 minutos, con amplia variación personal."}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){return[a*b*f,c*b,a/24*100,(a*d+b)*f];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara3793-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
var saved='en';try{saved=localStorage.getItem('ara3793-lang')||'en';}catch(e){}
setLang(saved);run();
</script></body></html>
HTML

  def self.serve
    server = HTTP::Server.new do |ctx|
      case {ctx.request.method, ctx.request.path}
      when {"GET", "/"}
        ctx.response.content_type = "text/html; charset=utf-8"
        ctx.response.print PAGE
      when {"GET", "/api/health"}
        ctx.response.content_type = "application/json"
        ctx.response.print %({"ok":true,"agent":"ara3793","port":#{PORT}})
      when {"GET", "/api/demo"}
        ctx.response.content_type = "application/json"
        ctx.response.print result_json(demo)
      when {"POST", "/api/calculate"}
        begin
          body = JSON.parse(ctx.request.body.not_nil!.gets_to_end)
          values = calculate(body["a"].as_f, body["b"].as_f, body["c"].as_f, body["d"].as_f,
            (body["variant"]?.try(&.as_i) || 1))
          ctx.response.content_type = "application/json"
          ctx.response.print result_json(values)
        rescue ex
          ctx.response.status_code = 400
          ctx.response.content_type = "application/json"
          ctx.response.print({"error" => ex.message}.to_json)
        end
      else
        ctx.response.status_code = 404
        ctx.response.print "not found"
      end
    end
    puts "ARA 3793 Astronomy Cycles Rhythm & Rest Estimator at http://127.0.0.1:#{PORT}"
    server.bind_tcp "127.0.0.1", PORT
    server.listen
  end

  def self.main(args : Array(String))
    lang = "en"
    args = args.reject do |arg|
      if arg.starts_with?("--lang=")
        lang = arg.split("=", 2)[1]
        true
      else
        false
      end
    end
    case args[0]?
    when "demo", nil
      name = {"pt" => NAME_PT, "es" => NAME_ES}.fetch(lang, NAME_EN)
      puts name
      puts result_json(demo)
    when "calculate"
      nums = args[1, 4].map(&.to_f)
      variant = args[5]?.try(&.to_i) || 1
      puts result_json(calculate(nums[0], nums[1], nums[2], nums[3], variant))
    when "grafico"
      path = args[1]? || "assets/grafico.svg"
      File.write(path, grafico_svg)
      puts "wrote #{path}"
    when "serve"
      serve
    when "--version", "version"
      puts "ara3793 #{VERSION}"
    else
      puts "usage: ara3793 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
