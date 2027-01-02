-- SPECCHIO DEFORMANTE (stella M, shield): lo specchio che rimanda i colpi resta. In piu' ne spunta un altro,
-- tutto ondulato, che ridacchia "DI LA' E' TUTTO AL CONTRARIO!" e scivola in piedi come una porta dritto
-- ATTRAVERSO il nemico (il cerchio e' l'avviso). Chi ci passa dentro esce rovesciato: confuso, coi comandi
-- al contrario, e quando parla gli escono le parole scritte a specchio ("!OTROTS OTTUT"). Lo specchio fa
-- una giravolta e ripassa indietro ancora piu' forte: "E RITORNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local W, HT = 3.6, 5.6

	local function mirror(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or Color3.fromRGB(205, 210, 225)
		local cV = item.colors[2] or Color3.fromRGB(160, 90, 220)
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local A = S.ground(G.pos(u) + d * 3)
		local B = S.ground(P + d * 7)
		local L = 3.4
		local glass = S.part({ size = Vector3.new(W, HT, 0.2), color = cS, mat = "Glass", transp = 0.15, life = L })
		local fr = {}
		for i = 1, 2 do
			fr[i] = S.part({ size = Vector3.new(0.5, HT + 0.5, 0.5), color = cV, life = L })
		end
		local waves = {}
		for i = 1, 3 do
			waves[i] = S.part({ size = Vector3.new(W, 0.25, 0.1), color = Color3.fromRGB(240, 240, 255), neon = true, transp = 0.4, life = L })
		end
		local st = { pos = A, face = d, turn = 0, t = 0 }
		S.loop(function(dt)
			if not glass.Parent then
				return false
			end
			st.t = st.t + dt
			local wob = math.sin(st.t * 12) * 0.12
			local w, h = W * (1 + wob), HT * (1 - wob)
			local mid = S.face(st.pos, st.face) * CFrame.Angles(0, st.turn, math.sin(st.t * 7) * 0.08) * CFrame.new(0, h / 2 + 0.3, 0)
			glass.Size = Vector3.new(w, h, 0.2)
			glass.CFrame = mid
			fr[1].CFrame = mid * CFrame.new(-w / 2, 0, 0)
			fr[2].CFrame = mid * CFrame.new(w / 2, 0, 0)
			for i = 1, 3 do
				local f = ((st.t * 0.9 + i / 3) % 1) - 0.5
				waves[i].CFrame = mid * CFrame.new(math.sin(st.t * 6 + i * 2) * 0.3, f * h, -0.15)
			end
			return st.t < L
		end, L)
		S.fx("spawn", { c = cV, pos = A, r = 2.5 })
		S.say(glass, "DI LA' E' TUTTO AL CONTRARIO!", cV, 0.9)
		-- una passata: lo specchio scivola da "from" a "to" e chi attraversa viene rovesciato
		local function pass(from, to, time, dmg, opts, word)
			local seen = {}
			local last = from + UP * 2
			S.anim(time, function(a)
				st.pos = from:Lerp(to, a)
				local now = st.pos + UP * 2
				if u.alive then
					local hitList = S.sweep(u, last, now, 2.2, dmg * k, opts, seen)
					for i = 1, #hitList do
						S.status(hitList[i], "confuse", 2)
						S.show("label", G.pos(hitList[i]) + UP * 5, { tx = word, c = c, size = 1 })
						S.show("bubble", hitList[i], { tx = "!OTROTS OTTUT", c = cS })
					end
				end
				last = now
			end)
		end
		S.warn(P, 3, 0.75, c)
		S.seq({
			{ 0.55, function()
				pass(A, B, 0.5, 5, { knock = 6, fx = item.fx, bag = bag }, "ZWOOP!")
			end },
			{ 1.1, function()
				S.say(glass, "E RITORNO!", cS, 0.6)
				S.anim(0.4, function(a)
					st.turn = a * math.pi
				end)
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 3, 0.85, c)
			end },
			{ 1.6, function()
				local back = S.ground(P - d * 6)
				pass(st.pos, back, 0.45, 8, { knock = 18, up = 10, stun = 0.4, fx = item.fx, bag = bag }, "POOWZ!")
			end },
			{ 2.8, function()
				S.fx("poof", { c = cV, pos = st.pos + UP * 2, r = 3 })
				S.fade(glass, 0.4)
				for i = 1, 2 do
					S.fade(fr[i], 0.4)
				end
				for i = 1, 3 do
					S.fade(waves[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			mirror(ps, item)
		end,
	}
end
