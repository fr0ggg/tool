-- CORONA D'ULIVO (stella T, buff): col ramoscello della pace tu e gli alleati vi rigenerate, come sempre.
-- In piu' una CORONA D'ULIVO gigante rotola come una ruota fino al nemico e gli fa un giro tutto attorno:
-- dove passa spuntano quattro ULIVI giovani, e sotto di lui si stende la RETE verde della raccolta (e'
-- l'avviso). Gli alberelli scuotono i rami, "FRUSC FRUSC!", e una pioggia di olive lo bombarda da tutte
-- le parti: "RACCOLTA!". Poi tirano su la rete per gli angoli, "OH ISSA!", e lo lanciano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(120, 150, 80)
	local SILVER = Color3.fromRGB(170, 190, 150)
	local OLIVE = Color3.fromRGB(85, 95, 40)
	local BARK = Color3.fromRGB(115, 95, 70)
	local NL = 9
	local R = 2.2
	local RC = 5

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[2] or LEAF
		local cO = item.colors[1] or OLIVE
		local cS = item.colors[3] or SILVER
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local leaves = {}
		for i = 1, NL do
			local isOlive = (i % 3 == 0)
			local sz = isOlive and 0.8 or 1.2
			leaves[i] = S.part({ shape = "Ball", size = Vector3.new(sz, sz, sz), color = isOlive and cO or cL, mat = "Grass", life = 1.9 })
		end
		local function ringDir(an)
			return -d * math.cos(an) + side * math.sin(an)
		end
		-- la corona: centro, direzione di marcia, distanza percorsa (per farla rotolare)
		local wr = { pos = S.ground(G.pos(u)) + d * 3 + UP * R, mv = d, dist = 0 }
		local function placeWreath()
			local phi = wr.dist / R
			for i = 1, NL do
				local a = phi + i * math.pi * 2 / NL
				leaves[i].CFrame = CFrame.new(wr.pos + (wr.mv * math.sin(a) + UP * math.cos(a)) * R)
			end
		end
		placeWreath()
		local start = wr.pos
		local C0 = P - d * RC + UP * R
		S.say(leaves[1], "IN PACE!", cL, 0.6)
		S.anim(0.35, function(a)
			local np = start:Lerp(C0, a)
			wr.dist = wr.dist + (np - wr.pos).Magnitude
			wr.pos = np
			placeWreath()
		end)
		local trees = {}
		local function sprout(j)
			local an = math.pi * 0.25 + (j - 1) * math.pi * 0.5
			local T = P + ringDir(an) * (RC + 1)
			local trunk = S.part({ size = Vector3.new(0.6, 3.2, 0.6), color = BARK, mat = "Wood", life = L - 0.4 })
			local top = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cS, mat = "Grass", life = L - 0.4 })
			trees[j] = { trunk = trunk, top = top, at = T }
			S.anim(0.25, function(a)
				local s = S.ease.back(a)
				trunk.CFrame = CFrame.new(T + UP * (1.6 * s - 1.6 * (1 - s)))
				top.CFrame = CFrame.new(T + UP * (3.6 * s))
			end)
		end
		local net
		S.seq({
			{ 0.35, function()
				local sprouted = 0
				S.anim(0.85, function(a)
					local np = P + ringDir(a * math.pi * 2) * RC + UP * R
					local mv = np - wr.pos
					if mv.Magnitude > 0.01 then
						wr.mv = Vector3.new(mv.X, 0, mv.Z).Unit
					end
					wr.dist = wr.dist + mv.Magnitude
					wr.pos = np
					placeWreath()
					while sprouted < 4 and a >= (sprouted + 0.5) / 4 do
						sprouted = sprouted + 1
						sprout(sprouted)
					end
				end)
				net = S.part({ size = Vector3.new(7, 0.15, 7), color = cL, mat = "Fabric", transp = 0.35, life = L, cf = CFrame.new(P + UP * 0.1) })
				S.say(P + UP * 6, "RETE PRONTA!", cL, 0.6)
				S.warn(P, 4, 1.25, c)
			end },
			{ 1.25, function()
				for i = 1, NL do
					S.fade(leaves[i], 0.3)
				end
				S.show("sparkle", wr.pos, { c = cL, n = 6 })
			end },
			{ 1.3, function()
				S.show("label", P + UP * 7, { tx = "FRUSC FRUSC!", c = cS, size = 1 })
				for j = 1, #trees do
					local t = trees[j]
					if t.top.Parent then
						S.anim(0.3, function(a)
							t.top.CFrame = CFrame.new(t.at + UP * 3.6 + side * math.sin(a * math.pi * 6) * 0.4)
						end)
						for m = 1, 2 do
							local o = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cO, life = 0.6 })
							S.fly(o, t.at + UP * 3.6, P + UP * (1.5 + m), 0.3, 1.5)
						end
					end
				end
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "RACCOLTA!", c = cO, size = 1.1 })
				S.hit(u, P, 4, 5 * k, { knock = 0, bag = bag })
			end },
			{ 1.8, function()
				S.say(P + UP * 7, "OH ISSA!", cL, 0.7)
				S.warn(P, 4.5, 0.7, c)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				if net and net.Parent then
					S.anim(0.25, function(a)
						local s = 7 - 4 * a
						net.Size = Vector3.new(s, 0.15 + a * 1.5, s)
						net.CFrame = CFrame.new(P + UP * (0.1 + 4 * S.ease.out(a)))
					end)
				end
				S.show("confetti", P + UP * 4, { c = cL, c2 = cO, n = 12 })
				S.hit(u, P, 4.5, 8 * k, { knock = 4, up = 40, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				if net then
					S.fade(net, 0.3)
				end
				for j = 1, #trees do
					S.fade(trees[j].trunk, 0.3)
					S.fade(trees[j].top, 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "corona d'ulivo")
		end,
	}
end
