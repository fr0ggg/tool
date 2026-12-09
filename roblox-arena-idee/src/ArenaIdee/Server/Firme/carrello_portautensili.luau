-- CARRELLO PORTAUTENSILI (stella S, mount): ci salti sopra e sfrecci per l'officina sparando bulloni come
-- sempre. Ogni tanto pero' inchioda davanti al nemico, "SCALA DI SERVIZIO!" (la corsia accesa e' l'avviso),
-- e i quattro cassetti schizzano fuori uno dopo l'altro, lunghissimi, ognuno piu' in alto di quello sotto,
-- fino ai suoi piedi: una SCALETTA di cassetti. A ogni gradino nuovo il nemico viene spinto su di uno,
-- "SU!", "SU!", "SU!", e dall'ultimo cassetto in cima il manico lo sbalza giu' dall'altra parte: "E GIU'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 35)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local NUM = 4

	local function stairs(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		S.hold(me, 2.7)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.8
		local box, knob = {}, {}
		for i = 1, NUM do
			box[i] = S.part({ size = Vector3.new(2.8, 0.9, 1), color = cR, mat = "Metal", life = L })
			knob[i] = S.part({ size = Vector3.new(1.4, 0.25, 0.3), color = cS, mat = "Metal", life = L })
		end
		-- gradino i: altezza, punto dove arriva (poco oltre il nemico) e quanto e' fuori (0..1)
		local y, tip = {}, {}
		for i = 1, NUM do
			y[i] = 0.5 + (i - 1) * 1.1
			tip[i] = P + d * ((i - 1) * 1.0 + 1.2)
		end
		local A = M + d * 1.4
		local st = { out = { 0, 0, 0, 0 }, flick = 0 }
		S.loop(function()
			if not box[1].Parent then
				return false
			end
			for i = 1, NUM do
				local a = A + UP * y[i]
				local b = a:Lerp(tip[i] + UP * y[i], st.out[i])
				local len = math.max(0.4, (b - a).Magnitude)
				local cf = CFrame.lookAt((a + b) / 2, b + d * 0.01)
				if i == NUM then
					cf = cf * CFrame.Angles(st.flick, 0, 0)
				end
				box[i].Size = Vector3.new(2.8, 0.9, len)
				box[i].CFrame = cf
				knob[i].CFrame = cf * CFrame.new(0, 0.1, -len / 2 - 0.15)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "SCALA DI SERVIZIO!", cR, 0.8)
		local far = tip[NUM]
		local lane = S.part({ size = Vector3.new(3, 0.1, math.max(1, (far - A).Magnitude)), color = c, neon = true, transp = 0.6, life = 1.4,
			cf = S.face(S.ground(A:Lerp(far, 0.5)) + UP * 0.08, d) })
		S.fade(lane, 1.3)
		S.warn(P, 3.5, 0.75, c)
		G.after(0.75, function()
			S.warn(tip[NUM] - d * 1.2, 3.5, 0.85, c)
		end, "carrello avviso")
		local WORDS = { "SU!", "SU!", "SU!", "E GIU'!" }
		for i = 1, NUM do
			G.after(0.75 + (i - 1) * 0.28, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.out[i] = S.ease.out(a)
				end)
				local q = tip[i] - d * 1.2
				S.show("label", q + UP * (y[i] + 3), { tx = WORDS[i], c = (i == NUM) and c or cS, size = 0.7 + i * 0.15 })
				if i < NUM then
					-- ogni gradino lo spinge su di uno, verso il prossimo
					local _, list = S.hit(me, q, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						local v = list[j].u
						if v.alive then
							G.knock(v, d * 6 + UP * 14)
						end
					end
				else
					-- in cima: il cassetto scatta col manico e lo sbalza giu'
					S.anim(0.15, function(a)
						st.flick = -0.5 * math.sin(a * math.pi)
					end)
					S.shake(q, 0.4)
					S.hit(me, q, 3.5, 8 * k, { knock = 28, up = 16, stun = 0.4, fx = item.fx, bag = rec })
				end
			end, "carrello gradino")
		end
		G.after(1.95, function()
			for i = NUM, 1, -1 do
				G.after(0.07 * (NUM - i), function()
					local o = st.out[i]
					S.anim(0.12, function(a)
						st.out[i] = o * (1 - a)
					end)
				end, "carrello chiude")
			end
			S.show("label", M + UP * 6, { tx = "CLAC CLAC CLAC!", c = cR, size = 0.8 })
		end, "carrello chiusura")
		G.after(2.5, function()
			for i = 1, NUM do
				S.fade(box[i], 0.2)
				S.fade(knob[i], 0.2)
			end
		end, "carrello via")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 2.7,
				next = G.now() + 0.4,
				fn = function(me, t)
					return stairs(me, t, rec)
				end,
			}
		end,
	}
end
