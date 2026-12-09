-- CARRELLO PORTAUTENSILI (stella S, mount): ci salti sopra e sfrecci per l'officina sparando bulloni come
-- sempre. Ogni tanto pero' inchioda e apre i cassetti a cascata, "CLAC CLAC CLAC!": da quello in alto esce
-- un METRO A NASTRO gigante. "QUANTO MISURI?": il nastro giallo si srotola dritto fino al nemico (il cerchio
-- e' l'avviso) e il gancetto di ferro lo pizzica, "CLIC!". Il nastro trema... e "ZAC!": si riavvolge di
-- scatto, il nemico viene strattonato verso il carrello e i cassetti si richiudono uno dopo l'altro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 35)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local YEL = Color3.fromRGB(255, 210, 40)
	local NUM = 4

	local function measure(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, YEL)
		S.hold(me, 2.6)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local H = math.clamp(S.height(model), 2.5, 5)
		local step = H / NUM
		local L = 2.7
		local box = {}
		for i = 1, NUM do
			box[i] = S.part({ size = Vector3.new(2.6, step * 0.85, 2), color = cR, mat = "Metal", life = L })
		end
		local case = S.part({ size = Vector3.new(1.6, 1.6, 0.9), color = YEL, life = L })
		local tape = S.part({ size = Vector3.new(0.9, 0.1, 1), color = YEL, transp = 1, life = L })
		local hook = S.part({ size = Vector3.new(1, 0.9, 0.3), color = cS, mat = "Metal", transp = 1, life = L })
		-- out[i] = quanto e' fuori il cassetto i (1 = in alto); ext = lunghezza del nastro (0..1)
		local st = { out = { 0, 0, 0, 0 }, ext = 0, shake = 0 }
		local C = M + d * 2.4 + UP * (H + 0.8)
		local T = P + UP * 1.4
		S.loop(function(dt, tt)
			if not box[1].Parent then
				return false
			end
			for i = 1, NUM do
				local p = M + d * (1 + st.out[i]) + UP * (H - (i - 0.5) * step)
				box[i].CFrame = CFrame.lookAt(p, p + d)
			end
			case.CFrame = CFrame.lookAt(C, C + d)
			local jig = UP * math.sin(tt * 55) * 0.25 * st.shake
			local tip = C:Lerp(T, st.ext) + jig
			local len = (tip - C).Magnitude
			if len > 0.2 then
				tape.Transparency = 0
				tape.Size = Vector3.new(0.9, 0.1, len)
				tape.CFrame = CFrame.lookAt((C + tip) / 2, tip)
				hook.Transparency = 0
				hook.CFrame = CFrame.lookAt(tip, tip + d)
			else
				tape.Transparency = 1
				hook.Transparency = 1
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "QUANTO MISURI?", YEL, 0.8)
		for i = 1, NUM do
			G.after(0.07 * i, function()
				S.anim(0.15, function(a)
					st.out[i] = (0.4 + i * 0.25) * S.ease.out(a)
				end)
			end, "carrello cassetto")
		end
		S.show("label", M + UP * (H + 3), { tx = "CLAC CLAC CLAC!", c = cR, size = 0.8 })
		S.warn(P, 3.2, 1.0, c)
		local caught = {}
		S.seq({
			{ 0.4, function()
				S.anim(0.55, function(a)
					st.ext = S.ease.out(a)
				end)
			end },
			{ 1.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local dist = math.floor((T - C).Magnitude + 0.5)
				S.show("label", T + UP * 3, { tx = "CLIC! " .. dist .. " METRI!", c = YEL, size = 0.9 })
				local _, list = S.hit(me, P, 3.2, 4 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
				caught = list or {}
				st.shake = 1
				S.warn(P, 3.5, 0.65, c)
			end },
			{ 1.65, function()
				st.shake = 0
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", M:Lerp(P, 0.5) + UP * 5, { tx = "ZAC!", c = cS, size = 1.3 })
				S.anim(0.18, function(a)
					st.ext = 1 - a
				end)
				S.hit(me, P, 3.5, 8 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #caught do
					local v = caught[i].u
					if v and v.alive then
						G.knock(v, -d * 38 + UP * 14)
					end
				end
				S.shake(C, 0.3)
			end },
			{ 1.95, function()
				for i = NUM, 1, -1 do
					G.after(0.06 * (NUM - i), function()
						local o = st.out[i]
						S.anim(0.12, function(a)
							st.out[i] = o * (1 - a)
						end)
					end, "carrello chiude")
				end
			end },
			{ 2.35, function()
				for i = 1, NUM do
					S.fade(box[i], 0.2)
				end
				S.fade(case, 0.2)
				S.fade(tape, 0.2)
				S.fade(hook, 0.2)
			end },
		})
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
				pause = 2.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					return measure(me, t, rec)
				end,
			}
		end,
	}
end
