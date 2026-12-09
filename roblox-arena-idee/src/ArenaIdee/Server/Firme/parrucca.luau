-- PARRUCCA (stella R, transform): la parruccona riccia e selvaggia ti trasforma in una bestia, come sempre.
-- In piu' un colpo di vento te la porta via, "UH-OH!", e lei se ne va per conto suo svolazzando come un
-- uccellino riccio fino al nemico: gli atterra in testa e gli cala sugli occhi, "CHI HA SPENTO LA LUCE?".
-- Poi i riccioli diventano MOLLE: "BOING!" e "BOING!" lo fanno saltellare sul posto (il cerchio e'
-- l'avviso), e al terzo, "SBOOOING!", lo sparano in alto. La parrucca fa un inchino e vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 210, 60)
	local ORANGE = Color3.fromRGB(245, 130, 40)
	local STEEL = Color3.fromRGB(190, 190, 200)
	local NC = 6

	local function go(ps, item)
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
		local c1 = item.colors[1] or YELLOW
		local c2 = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local L = 3.1
		local top = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = c1, mat = "Fabric", life = L })
		local curls, springs = {}, {}
		for i = 1, NC do
			curls[i] = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = L })
			springs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = STEEL, mat = "Metal", transp = 1, life = L })
		end
		-- pos = centro della parrucca, spr = lunghezza delle molle, bob = saltello
		local st = { pos = u.root.Position + UP * 3, spr = 0, bob = 0, flap = 1 }
		S.loop(function(dt, t)
			if not top.Parent then
				return false
			end
			local C = st.pos + UP * (st.spr + st.bob)
			top.CFrame = CFrame.new(C)
			for i = 1, NC do
				local ang = i * 2 * math.pi / NC + t * 0.8
				local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
				local lift = math.sin(t * 16 + i * 1.7) * 0.5 * st.flap
				local cp = C + out * 1.9 - UP * 0.7 + UP * lift
				curls[i].CFrame = CFrame.new(cp)
				if st.spr > 0.1 then
					local foot = st.pos + out * 1.9 - UP * 0.9
					springs[i].Transparency = 0
					springs[i].Size = Vector3.new(st.spr + 0.3, 0.5, 0.5)
					springs[i].CFrame = CFrame.new((foot + cp) / 2) * CFrame.Angles(0, 0, math.pi / 2)
				else
					springs[i].Transparency = 1
				end
			end
			return true
		end, L)
		S.say(u.root, "UH-OH!", c1, 0.6)
		local from = st.pos
		local head = P + UP * 5.2
		S.anim(0.7, function(a)
			st.pos = from:Lerp(head, a) + UP * (6 * 4 * a * (1 - a)) + Vector3.new(math.sin(a * 20), 0, 0) * 0.6
		end, function()
			st.flap = 0.2
			S.say(head + UP * 3, "CHI HA SPENTO LA LUCE?", c2, 0.7)
			S.status(e, "confuse", 2)
		end)
		S.warn(P, 3.4, 1.9, c)
		local function boing(at, dmg, up, txt, size)
			S.seq({
				{ at - 0.25, function()
					S.anim(0.25, function(a)
						st.spr = 1.6 * a
					end)
				end },
				{ at, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 8, { tx = txt, c = c1, size = size })
					S.hit(u, P, 3.4, dmg, { knock = 3, up = up, fx = item.fx, bag = bag })
					S.anim(0.3, function(a)
						st.spr = 1.6 * (1 - a)
						st.bob = 2.5 * math.sin(a * math.pi)
					end)
				end },
			})
		end
		boing(1.3, 3 * k, 14, "BOING!", 0.9)
		boing(1.85, 3 * k, 18, "BOING!", 1)
		S.seq({
			{ 1.95, function()
				-- la parrucca segue la testa del nemico: il cerchio dell'ultimo salto resta fermo da qui
				if e.alive and (S.ground(G.pos(e)) - P).Magnitude < 12 then
					P = S.ground(G.pos(e))
					local p0 = st.pos
					S.anim(0.15, function(a)
						st.pos = p0:Lerp(P + UP * 5.2, a)
					end)
				end
				S.warn(P, 3.8, 0.65, c)
			end },
		})
		boing(2.6, 8 * k, 42, "SBOOOING!", 1.4)
		S.seq({
			{ 2.7, function()
				st.flap = 1
				local p0 = st.pos
				S.anim(0.4, function(a)
					st.pos = p0 + UP * 9 * a
				end)
				S.fade(top, 0.4)
				for i = 1, NC do
					S.fade(curls[i], 0.4)
					S.remove(springs[i], 0.05)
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
			end, "parrucca")
		end,
	}
end
