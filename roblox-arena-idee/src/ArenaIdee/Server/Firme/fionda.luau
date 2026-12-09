-- FIONDA (stella C, arma): i tiri normali restano. Ogni terzo tiro "TIRA... TIRA...": l'elastico si allunga
-- dietro di te (barra "TENSIONE") e al posto del sasso carichi una NOCE GIGANTE. "SFIUUU!": la noce vola ad
-- arco sopra il nemico (a terra tre cerchi: l'avviso) e lassu' si spacca, "CRAC!". I due mezzi gusci
-- picchiano a destra e a sinistra di lui, "TOC! TOC!", e subito dopo il gheriglio gli piomba proprio in
-- mezzo: "GHERIGLIO-BUM!", con un colpo che lo spinge lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BAND = Color3.fromRGB(230, 60, 60)
	local SHELL = Color3.fromRGB(150, 100, 55)
	local KERNEL = Color3.fromRGB(225, 190, 120)

	local function handPos(u, dir)
		local chest = u.root.Position + UP * 0.8
		local m = G.muzzle and G.muzzle(u)
		if not m or (m - chest).Magnitude > 8 then
			m = chest + dir * 1.8
		end
		return m
	end

	local function walnut(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or BAND)
		local dir = S.dir(u, ps.aim)
		item.ready = math.max(item.ready or 0, G.now() + 1.5)
		local e = S.enemy(u, 36)
		local P = e and S.ground(G.pos(e)) or S.ground(S.aim(u, ps.aim, 30))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local spots = { P + side * 2.5, P - side * 2.5 }
		S.warn(P, 3.2, 1.7, c)
		S.warn(spots[1], 2.6, 1.55, SHELL)
		S.warn(spots[2], 2.6, 1.55, SHELL)

		-- l'elastico che si allunga dietro
		S.say(u.model, "TIRA... TIRA...", c, 0.8)
		S.show("meter", u, { tx = "TENSIONE", c = c, dur = 0.7 })
		local bandL = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, neon = true, life = 0.9 })
		local bandR = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, neon = true, life = 0.9 })
		S.anim(0.75, function(a)
			if not (u.alive and u.root and bandL.Parent) then
				return
			end
			local h = handPos(u, dir)
			local sd = Vector3.new(-dir.Z, 0, dir.X) * 0.5
			local back = h - dir * (1 + 6 * S.ease.out(a))
			local function stretch(p, from, to)
				p.Size = Vector3.new(0.12, 0.12, (to - from).Magnitude)
				p.CFrame = CFrame.lookAt((from + to) / 2, to)
			end
			stretch(bandL, h + sd, back)
			stretch(bandR, h - sd, back)
		end, function()
			S.remove(bandL)
			S.remove(bandR)
		end)

		S.seq({
			{ 0.75, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "SFIUUU!", c, 0.6)
				local nut = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = SHELL, mat = "Wood", life = 1 })
				S.fly(nut, handPos(u, dir), P + UP * 7, 0.55, 4, function()
					S.remove(nut)
				end, 2)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				local top = P + UP * 7
				S.show("label", top + UP * 2, { tx = "CRAC!", c = SHELL, size = 1.2 })
				S.show("props", top, { mode = "wedge", c = SHELL, n = 4, size = 0.3 })
				for i = 1, 2 do
					local half = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = SHELL, mat = "Wood", life = 0.8 })
					S.fly(half, top + spots[i] - P, spots[i] + UP * 0.9, 0.25, 0, function()
						S.remove(half)
						if not u.alive then
							return
						end
						S.fx("thud", { pos = spots[i], r = 2 })
						S.say(spots[i] + UP * 2.5, "TOC!", SHELL, 0.4)
						S.hit(u, spots[i], 2.8, 3 * k, { knock = 6, fx = item.fx, bag = w })
					end, 1.5)
				end
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				local ker = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = KERNEL, mat = "Sand", life = 1.2 })
				S.fly(ker, P + UP * 7, P + UP * 1, 0.25, 0, function()
					if not u.alive then
						S.remove(ker)
						return
					end
					S.show("label", P + UP * 6, { tx = "GHERIGLIO-BUM!", c = KERNEL, size = 0.9 })
					S.shake(P, 0.6)
					S.fx("poof", { pos = P, r = 3, c = KERNEL })
					S.hit(u, P, 3.2, 7 * k, { knock = 34, up = 6, stun = 0.4, fx = item.fx, bag = w })
					S.fade(ker, 0.6)
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 3 ~= 0 then
				return false
			end
			return walnut(ps, item, w)
		end,
	}
end
