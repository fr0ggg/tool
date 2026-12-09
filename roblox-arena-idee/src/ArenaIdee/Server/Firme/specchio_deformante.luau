-- SPECCHIO DEFORMANTE (stella M, shield): lo specchio che rimanda i colpi resta. In piu' ne spunta un
-- altro tutto di GELATINA: si allunga, si schiaccia, il vetro fa le onde e lui ridacchia "SONO TUTTO
-- STORTO!". Va verso il nemico a balzi molleggiati, "BOING!", poi fa un salto altissimo e gli ricade
-- addosso a faccia in giu': "SPLAT!" (il cerchio e' l'avviso), che lo lascia confuso. Steso per terra
-- trema come un budino e poi fa da tappeto elastico: "BOIIING!", e chi c'e' sopra vola in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local W, HT = 3.4, 5.4

	local function jelly(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or Color3.fromRGB(205, 210, 225)
		local cV = item.colors[2] or Color3.fromRGB(160, 90, 220)
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		A = A + d * 3
		local L = 3.4
		local glass = S.part({ size = Vector3.new(W, HT, 0.2), color = cS, mat = "Glass", transp = 0.15, life = L })
		local fr = {}
		for i = 1, 4 do
			fr[i] = S.part({ size = Vector3.new(0.5, 0.5, 0.5), color = cV, life = L })
		end
		local waves = {}
		for i = 1, 3 do
			waves[i] = S.part({ size = Vector3.new(W, 0.25, 0.1), color = Color3.fromRGB(240, 240, 255), neon = true, transp = 0.4, life = L })
		end
		-- st: posizione, salto, schiacciamento (sx/sy), inclinazione (tilt: 0 in piedi, 1 steso)
		local st = { pos = A, y = 0, sq = 0, tilt = 0, t = 0 }
		S.loop(function(dt)
			if not glass.Parent then
				return false
			end
			st.t = st.t + dt
			local wob = math.sin(st.t * 14) * 0.12
			local sx = 1 + st.sq + wob
			local sy = 1 - st.sq - wob
			local w, h = W * sx, HT * sy
			local base = S.face(st.pos + UP * st.y, d) * CFrame.Angles(-st.tilt * math.pi / 2, 0, 0)
			local mid = base * CFrame.new(0, h / 2 + 0.2, 0)
			glass.Size = Vector3.new(w, h, 0.2)
			glass.CFrame = mid
			fr[1].Size = Vector3.new(0.5, h + 0.5, 0.5)
			fr[1].CFrame = mid * CFrame.new(-w / 2, 0, 0)
			fr[2].Size = Vector3.new(0.5, h + 0.5, 0.5)
			fr[2].CFrame = mid * CFrame.new(w / 2, 0, 0)
			fr[3].Size = Vector3.new(w + 0.5, 0.5, 0.5)
			fr[3].CFrame = mid * CFrame.new(0, h / 2, 0)
			fr[4].Size = Vector3.new(w + 0.5, 0.5, 0.5)
			fr[4].CFrame = mid * CFrame.new(0, -h / 2, 0)
			for i = 1, 3 do
				local f = ((st.t * 0.8 + i / 3) % 1) - 0.5
				waves[i].Size = Vector3.new(w * (0.8 + math.sin(st.t * 9 + i) * 0.15), 0.25, 0.1)
				waves[i].CFrame = mid * CFrame.new(math.sin(st.t * 6 + i * 2) * 0.3, f * h, -0.15)
			end
			return st.t < L
		end, L)
		S.fx("spawn", { c = cV, pos = A, r = 2.5 })
		S.say(glass, "SONO TUTTO STORTO!", cV, 0.9)
		local function hop(to, hh, time, done)
			local from = st.pos
			S.anim(time, function(a)
				st.pos = from + (to - from) * a
				st.y = 4 * hh * a * (1 - a)
				st.sq = -0.25 * math.sin(a * math.pi)
			end, function()
				st.y = 0
				S.anim(0.25, function(a)
					st.sq = 0.35 * (1 - a) * math.cos(a * 8)
				end)
				if done then
					done()
				end
			end)
		end
		S.warn(P, 4, 1.25, c)
		local M = A + (P - A) * 0.45
		hop(M, 3, 0.35, function()
			S.show("label", M + UP * 6, { tx = "BOING!", c = cS, size = 0.9 })
			G.after(0.15, function()
				-- il salto altissimo che finisce steso sul nemico (in tutto 1,25 s dall'avviso)
				local from = st.pos
				local back = P - d * (HT / 2)
				S.anim(0.75, function(a)
					st.pos = from + (back - from) * a
					st.y = 4 * 9 * a * (1 - a)
					st.sq = -0.3 * math.sin(a * math.pi)
					st.tilt = a * a
				end, function()
					st.y = 0
					st.tilt = 1
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "SPLAT!", c = cV, size = 1.3 })
					S.fx("poof", { c = cS, pos = P, r = 4 })
					S.shake(P, 0.8)
					local _, list = S.hit(u, P, 4, 10 * k, { knock = 8, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.5)
					end
					S.anim(0.6, function(a)
						st.sq = 0.3 * (1 - a) * math.sin(a * 20)
					end)
					S.warn(P, 3.5, 0.6, Color3.fromRGB(255, 120, 220))
					G.after(0.6, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = "BOIIING!", c = cS, size = 1.2 })
						S.show("ring", P + UP * 0.5, { c = cV, r = 4, dur = 0.4 })
						S.anim(0.35, function(a)
							st.y = 3 * math.sin(a * math.pi)
							st.tilt = 1 - a
						end)
						S.hit(u, P, 3.5, 4 * k, { knock = 4, up = 32, fx = item.fx, bag = bag })
					end, "specchio tappeto")
				end)
			end, "specchio salto")
		end)
		G.after(2.9, function()
			S.fx("poof", { c = cV, pos = P + UP * 2, r = 3 })
			S.fade(glass, 0.4)
			for i = 1, 4 do
				S.fade(fr[i], 0.4)
			end
			for i = 1, 3 do
				S.fade(waves[i], 0.4)
			end
		end, "specchio via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			jelly(ps, item)
		end,
	}
end
