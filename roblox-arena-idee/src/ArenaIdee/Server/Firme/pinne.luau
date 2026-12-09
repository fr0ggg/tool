-- PINNE (stella I, potenziamento): ciaf ciaf, corri veloce e salti come sempre. In piu' un paio di pinne
-- giganti (senza nessuno dentro!) parte dal tuo fianco e cammina goffa verso il nemico, "CIAF! CIAF!",
-- un cerchio a ogni passo prima che la pinna sbatta giu'. Arrivate da lui si fermano, si alzano insieme
-- per il SALTO DELLA RANA e ricadono tutte e due: "SPLAT!", e resta una pozza scivolosa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 215, 40)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local WATER = Color3.fromRGB(80, 180, 240)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, WATER)
		local col = item.colors[1] or YEL
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local fl = {}
		for i = 1, 2 do
			fl[i] = {
				blade = S.part({ size = Vector3.new(2.6, 0.35, 5) * sz, color = col, life = 3.6 }),
				strap = S.part({ size = Vector3.new(2.8, 1, 1) * sz, color = item.colors[2] or BLACK, life = 3.6 }),
				pos = S.ground(G.pos(u) + side * (i == 1 and 1.4 or -1.4)),
				lift = 0,
			}
		end
		local function put(i)
			local f = fl[i]
			if not f.blade.Parent then
				return
			end
			local cf = S.face(f.pos + UP * (0.25 + f.lift), d) * CFrame.Angles(-math.min(0.6, f.lift * 0.15), 0, 0)
			f.blade.CFrame = cf * CFrame.new(0, 0, -1.2 * sz)
			f.strap.CFrame = cf * CFrame.new(0, 0.5 * sz, 1 * sz)
		end
		put(1)
		put(2)
		S.say(fl[1].blade, "CIAF CIAF!", col, 0.7)
		local P
		local function step(i, to, t)
			local f = fl[i]
			S.warn(to, 2.5 * sz, 0.55, c)
			local from = f.pos
			S.anim(0.55, function(a)
				f.pos = from:Lerp(to, a)
				f.lift = 3.5 * math.sin(a * math.pi)
				put(i)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", to + UP * 3, { tx = "CIAF!", c = col, size = 0.8 })
				S.show("smoke", to, { c = WATER, n = 2 })
				S.hit(u, to, 2.5 * sz, 4 * k, { knock = 12, fx = item.fx, bag = bag })
			end)
		end
		S.seq({
			{ 0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				local dd = G.flatDir(G.pos(u), P)
				if dd.Magnitude > 0.1 then
					d = dd
					side = Vector3.new(-d.Z, 0, d.X)
				end
				local O = S.ground(G.pos(u))
				for s = 1, 4 do
					G.after((s - 1) * 0.35, function()
						if u.alive then
							local i = (s % 2 == 1) and 1 or 2
							local sgn = (i == 1) and 1 or -1
							step(i, S.ground(O:Lerp(P, s / 4) + side * 1.4 * sgn * sz), s)
						end
					end, "pinne passo")
				end
			end },
			-- SALTO DELLA RANA
			{ 1.9, function()
				if not (P and u.alive) then
					return
				end
				S.say(P + UP * 7, "SALTO DELLA RANA!", col, 0.8)
				S.warn(P, 4.5, 0.65, c)
				for i = 1, 2 do
					local f = fl[i]
					local from = f.pos
					local sgn = (i == 1) and 1 or -1
					local to = S.ground(P + side * 1.4 * sgn * sz)
					S.anim(0.65, function(a)
						f.pos = from:Lerp(to, a)
						f.lift = 7 * math.sin(a * math.pi) + (1 - a) * 0
						put(i)
					end)
				end
			end },
			{ 2.55, function()
				if not (P and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPLAT!", c = col, size = 1.4 })
				S.show("ring", P + UP * 0.2, { c = c, r = 4.5, dur = 0.8 })
				S.fx("geyser", { c = c, pos = P, r = 3 })
				S.hit(u, P, 4.5, 7 * k, { knock = 25, up = 14, slow = 1.5, fx = item.fx, bag = bag })
				S.part({ shape = "Cylinder", size = Vector3.new(0.1, 7, 7), color = c, mat = "Glass", transp = 0.5, life = 1.2,
					cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2) })
			end },
			{ 2.9, function()
				for i = 1, 2 do
					if fl[i].blade.Parent then
						S.fade(fl[i].blade, 0.5)
						S.fade(fl[i].strap, 0.5)
					end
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
			run(ps, item)
		end,
	}
end
