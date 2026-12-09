-- KARATEKA (stella G, arma da mischia): la combo normale resta. Al primo colpo e poi ogni quarto, tra te e
-- il nemico spuntano tre candele accese in fila e a terra si accende la corsia (l'avviso). Tu respiri
-- piano ("...RESPIRA..."), poi "KIAI!": un pugno a vuoto manda un anello di vento lungo la fila che spegne
-- le candele una dopo l'altra ("PUFF! PUFF! PUFF!") e arriva addosso al nemico, spingendolo via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WAX = Color3.fromRGB(250, 245, 230)
	local FLAME = Color3.fromRGB(255, 170, 40)
	local WIND = Color3.fromRGB(220, 240, 255)

	local function windPunch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local fxc = G.fxColor(item.fx, WIND)
		local from = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(from, P)
		local L = math.max(6, (P - from).Magnitude)
		local candles = {}
		for i = 1, 3 do
			local at = S.ground(from + d * (L * (0.15 + 0.22 * i)))
			local c = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.5, 0.5), color = WAX, life = 2.2,
				cf = CFrame.new(at + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2) })
			local f = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.6, 0.4), color = FLAME, neon = true, life = 2.2, cf = CFrame.new(at + UP * 1.9) })
			candles[i] = { c = c, f = f, at = at, d = L * (0.15 + 0.22 * i) }
			S.anim(0.2, function(a)
				if c.Parent then
					c.CFrame = CFrame.new(at + UP * (0.8 * a)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end)
		end
		S.say(u.model, "...RESPIRA...", WAX, 0.8)
		for i = 1, 3 do
			S.warn(candles[i].at, 2.2, 0.8, fxc)
		end
		S.warn(P, 3, 0.85, fxc)
		G.after(0.85, function()
			if not u.alive then
				return
			end
			S.show("label", from + UP * 5, { tx = "KIAI!", c = fxc, size = 1.3 })
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4, 4), color = fxc, neon = true, transp = 0.4, life = 1 })
			local seen, prev = {}, from + UP * 2
			local endAt = P + d * 2
			local total = (endAt - from).Magnitude
			S.anim(0.35, function(a)
				local now = from + d * (total * a) + UP * 2
				if disc.Parent then
					disc.CFrame = CFrame.lookAt(now, now + d) * CFrame.Angles(0, math.pi / 2, 0)
				end
				for i = 1, 3 do
					local cd = candles[i]
					if cd.f.Parent and total * a >= cd.d then
						S.remove(cd.f)
						S.show("smoke", cd.at + UP * 2, { c = WAX, n = 3, r = 0.8 })
						S.say(cd.at + UP * 3, "PUFF!", WAX, 0.5)
					end
				end
				if u.alive then
					S.sweep(u, prev, now, 2.4, 8 * k, { knock = 40, fx = item.fx, bag = w }, seen)
				end
				prev = now
			end, function()
				S.fade(disc, 0.3)
				if u.alive then
					S.fx("pulse", { c = fxc, pos = P, r = 3 })
					S.hit(u, P, 3, 3 * k, { knock = 30, stun = 0.5, fx = item.fx, bag = w, skip = seen })
				end
			end)
		end, "karateka vento")
		G.after(1.6, function()
			for i = 1, 3 do
				S.fade(candles[i].c, 0.4)
			end
			if u.alive then
				S.say(u.model, "OSS.", WAX, 0.6)
			end
		end, "karateka")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			windPunch(ps, item, w)
		end,
	}
end
