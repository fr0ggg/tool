-- TAPPI PER LE ORECCHIE (stella P, buff): con i tappi non senti piu' niente e stordimenti e incantesimi ti
-- scivolano via, come sempre ("NON TI SENTO!"; se ti colpiscono rispondi solo "EH? COSA?"). In piu' due
-- tappi di spugna giganti ti saltano fuori dalle orecchie, si arrotolano fini fini, "SQUISH!", e volano ai
-- due lati del nemico. Li' fanno quello che fanno sempre i tappi di spugna: si rigonfiano piano piano,
-- "FFFUUUUU..." (il cerchio e' l'avviso), sempre piu' grossi... e alla fine "POMF!": lo schiacciano in mezzo
-- come un panino morbido e lo sparano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 50)
	local CORD = Color3.fromRGB(60, 140, 230)

	local function plugs(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local c = G.fxColor(item.fx, cO)
		-- "EH? COSA?": i colpi presi per un po' non si sentono nemmeno
		local lastT = 0
		S.onHurt(u, function()
			if G.now() - lastT > 0.9 and u.alive then
				lastT = G.now()
				S.say(u.model, "EH? COSA?", cO, 0.6)
			end
		end, 4)
		S.say(u.model, "NON TI SENTO!", cO, 0.8)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local me = G.pos(u)
		local pl = {}
		for i = 1, 2 do
			local sgn = i == 1 and 1 or -1
			pl[i] = {
				p = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.8, 1.8), color = cO, mat = "Fabric", life = L }),
				pos = me + UP * 2.5 + side * sgn * 1.6,
				dia = 1.8,
				len = 2.6,
				sgn = sgn,
				spin = 0,
			}
		end
		local cord = S.part({ size = Vector3.new(0.15, 0.15, 1), color = CORD, life = L })
		S.loop(function(dt, t)
			if not cord.Parent then
				return false
			end
			for i = 1, 2 do
				local q = pl[i]
				q.p.Size = Vector3.new(q.len, q.dia, q.dia)
				q.p.CFrame = CFrame.new(q.pos) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(q.spin, 0, 0)
			end
			local a, b = pl[1].pos, pl[2].pos
			local mid = (a + b) / 2 + UP * 0.5
			cord.Size = Vector3.new(0.15, 0.15, math.max(0.2, (b - a).Magnitude))
			cord.CFrame = CFrame.lookAt(mid, b + UP * 0.5)
			return true
		end, L)
		-- 1) escono dalle orecchie e si arrotolano fini fini
		for i = 1, 2 do
			local q = pl[i]
			local a0 = q.pos
			S.anim(0.25, function(a)
				q.pos = a0 + side * q.sgn * 1.4 * a + UP * a
			end)
		end
		G.after(0.3, function()
			S.show("label", me + UP * 6, { tx = "SQUISH!", c = cO, size = 1 })
			S.anim(0.3, function(a, dt)
				for i = 1, 2 do
					pl[i].dia = 1.8 - 1.1 * a
					pl[i].len = 2.6 + 1.2 * a
					pl[i].spin = pl[i].spin + dt * 25
				end
			end)
		end, "tappi squish")
		-- 2) volano ai lati del nemico
		G.after(0.65, function()
			if not u.alive then
				return
			end
			for i = 1, 2 do
				local q = pl[i]
				local from = q.pos
				local to = P + side * q.sgn * 3.2 + UP * 2.2
				S.anim(0.4, function(a)
					q.pos = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 5
				end)
			end
		end, "tappi volo")
		-- 3) si rigonfiano piano piano... POMF!
		G.after(1.05, function()
			if not u.alive then
				return
			end
			S.warn(P, 4.5, 1.05, c)
			S.say(P + UP * 9, "FFFUUUUU...", cO, 1)
			S.anim(1.05, function(a)
				for i = 1, 2 do
					pl[i].dia = 0.7 + 3.3 * a * a
					pl[i].len = 3.8 - 0.4 * a
				end
			end)
		end, "tappi gonfia")
		G.after(2.12, function()
			if not u.alive then
				return
			end
			S.anim(0.1, function(a)
				for i = 1, 2 do
					pl[i].dia = 4 + 1.5 * a
					pl[i].pos = P + side * pl[i].sgn * (3.2 - 1.2 * a) + UP * 2.2
				end
			end)
			S.show("label", P + UP * 8, { tx = "POMF!", c = cO, size = 1.4 })
			S.show("props", P + UP * 3, { c = cO, mode = "ball", n = 6 })
			S.hit(u, P, 4.5, 8 * k, { knock = 8, up = 16, fx = item.fx, bag = bag })
		end, "tappi pomf")
		G.after(2.8, function()
			S.fade(pl[1].p, 0.3)
			S.fade(pl[2].p, 0.3)
			S.fade(cord, 0.3)
		end, "tappi via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				plugs(ps, item)
			end, "tappi")
		end,
	}
end
