-- ALI DI METALLO (stella Q, move): "CLAC!", le ali di metallo si aprono e ti portano in alto come sempre.
-- In piu' le ali perdono le loro PIUME DI LATTA: cinque lamiere a forma di piuma volano sopra il nemico e si
-- piantano a terra tutt'attorno a lui, "TUNC! TUNC! TUNC!", come un recinto che lo rallenta (il cerchio e'
-- l'avviso). Le piume vibrano e ronzano, poi le ali chiamano "RIENTRO!": tutte e cinque scattano verso il
-- centro e si chiudono su di lui a stella, "CLANG!", fanno una piroetta e tornano al loro posto: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local RED = Color3.fromRGB(210, 50, 50)
	local N = 5

	local function orient(pos, v)
		return CFrame.lookAt(pos, pos + v) * CFrame.Angles(-math.pi / 2, 0, 0)
	end

	local function act(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local fs = {}
		for i = 1, N do
			local ang = (i - 1) * math.pi * 2 / N
			local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
			local spread = (i - 3) / 2
			fs[i] = {
				p = S.part({ shape = "Wedge", size = Vector3.new(0.25, 3.4, 1.2), color = (i == 3) and cR or cS, mat = "Metal", life = L }),
				rivet = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cR, mat = "Metal", life = L }),
				out = out,
				ring = P + out * 4.2,
				back = side * spread * 1.6 - d * 0.8 + UP * (2 + math.abs(spread) * 0.6),
				pos = G.pos(u),
				tip = (side * spread + UP - d * 0.2).Unit,
				home = true,
				buzz = 0,
			}
		end
		S.loop(function(dt, t)
			if not fs[1].p.Parent then
				return false
			end
			for i = 1, N do
				local f = fs[i]
				if f.home and u.alive then
					f.pos = G.pos(u) + f.back
				end
				local w = math.sin(t * 40 + i) * 0.12 * f.buzz
				local cf = orient(f.pos, f.tip) * CFrame.Angles(w, 0, w)
				f.p.CFrame = cf
				f.rivet.CFrame = cf * CFrame.new(0, -1.4, 0)
			end
			return true
		end, L)
		S.show("label", G.pos(u) + UP * 6, { tx = "CLAC!", c = cS, size = 1 })
		S.warn(P, 4.6, 0.8, c)
		-- le piume volano e si piantano attorno al nemico
		for i = 1, N do
			G.after(0.15 + (i - 1) * 0.08, function()
				local f = fs[i]
				if not (u.alive and f.p.Parent) then
					return
				end
				f.home = false
				local from = f.pos
				local to = f.ring + UP * 1.4
				S.anim(0.5, function(a)
					local p = from:Lerp(to, a) + UP * (6 * 4 * a * (1 - a))
					local v = (p - f.pos)
					if v.Magnitude > 0.05 then
						f.tip = v.Unit
					end
					f.pos = p
				end, function()
					f.tip = (f.out * 0.3 + UP).Unit
					S.fx("thud", { pos = f.ring, r = 1.2 })
				end)
			end, "ali piuma")
		end
		G.after(0.95, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "TUNC! TUNC! TUNC!", c = cS, size = 1 })
			S.hit(u, P, 4.6, 2 * k, { knock = 0, slow = 1.4, fx = item.fx, bag = bag })
			for i = 1, N do
				fs[i].buzz = 1
			end
		end, "ali recinto")
		G.after(1.35, function()
			if not u.alive then
				return
			end
			S.say(G.pos(u) + UP * 5, "RIENTRO!", cR, 0.7)
			S.warn(P, 3.2, 0.85, c)
		end, "ali rientro")
		-- si chiudono a stella sul nemico
		G.after(1.9, function()
			if not u.alive then
				return
			end
			for i = 1, N do
				local f = fs[i]
				f.buzz = 0
				local from = f.pos
				S.anim(0.3, function(a)
					f.pos = from:Lerp(P + f.out * 1.2 + UP * 2.6, S.ease.inOut(a))
					f.tip = (-f.out + UP * (1 - a)).Unit
				end)
			end
			G.after(0.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6.5, { tx = "CLANG!", c = cR, size = 1.3 })
				S.fx("pop", { c = cS, pos = P + UP * 2.6, r = 2.5 })
				S.hit(u, P, 3.2, 9 * k, { knock = 16, stun = 0.6, fx = item.fx, bag = bag })
			end, "ali stella")
		end, "ali chiusura")
		-- piroetta e ritorno sulla schiena
		G.after(2.55, function()
			for i = 1, N do
				local f = fs[i]
				local from = f.pos
				S.anim(0.5, function(a)
					if u.alive then
						local spin = a * math.pi * 2
						local o = f.out * math.cos(spin) + Vector3.new(-f.out.Z, 0, f.out.X) * math.sin(spin)
						f.pos = from:Lerp(G.pos(u) + f.back, a) + o * 1.5 * math.sin(a * math.pi)
						f.tip = (o * (1 - a) + UP - d * 0.2).Unit
					end
				end, function()
					f.home = true
				end)
			end
			G.after(0.55, function()
				if u.alive then
					S.show("label", G.pos(u) + UP * 6, { tx = "CLAC!", c = cS, size = 1 })
				end
				for i = 1, N do
					S.fade(fs[i].p, 0.4)
					S.fade(fs[i].rivet, 0.4)
				end
			end, "ali clac")
		end, "ali ritorno")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				act(ps, item)
			end, "ali_meccaniche")
		end,
	}
end
