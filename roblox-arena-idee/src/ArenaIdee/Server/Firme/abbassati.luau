-- ABBASSATI (stella K, buff): ti fai minuscolo di colpo e i colpi ti passano sopra, come sempre. In piu'
-- alle tue spalle si pianta un PUNTO ESCLAMATIVO gigante: "ATTENZIONEEE!". Barcolla avanti e indietro
-- (per terra si accende la corsia), poi cade in avanti come un albero tagliato, sopra di te (tanto sei
-- piccolo!) e dritto sul nemico: "TUMP!". Il suo puntino rotola dietro e gli rimbalza in testa: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 40)
	local BLACK = Color3.fromRGB(30, 30, 30)

	local function topple(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[1] or YELLOW)
		local c2 = item.colors[2] or BLACK
		local P = S.ground(G.pos(e))
		local B = S.ground(G.pos(u))
		local d = G.flatDir(B, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		B = B - d * 1.5
		local L = math.clamp((P - B).Magnitude - 1, 8, 20)
		local axis = UP:Cross(d)
		local st = { ang = 0, grow = 0, dot = B + UP * 0.9 }
		local bar = S.part({ size = Vector3.new(1.8, L, 1.8), color = c, neon = true, life = 3.8 })
		local band = S.part({ size = Vector3.new(1.9, 0.5, 1.9), color = c2, life = 3.8 })
		local dot = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = c, neon = true, life = 3.8 })
		S.loop(function(dt, t)
			if not bar.Parent then
				return false
			end
			local rot = CFrame.new(B + UP * 2.2) * CFrame.fromAxisAngle(axis, st.ang)
			local h = L * st.grow
			bar.Size = Vector3.new(1.8, math.max(0.1, h), 1.8)
			bar.CFrame = rot * CFrame.new(0, h / 2, 0)
			band.CFrame = rot * CFrame.new(0, h * 0.75, 0)
			dot.CFrame = CFrame.new(st.dot)
			return true
		end, 3.8)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(B + UP * (L + 3), "ATTENZIONEEE!", c, 1)
		-- la corsia: tre cerchi lungo la caduta
		for i = 1, 3 do
			S.warn(B + d * (L * i / 3), 3, 1.55, c)
		end
		S.anim(0.9, function(a)
			st.ang = math.sin(a * math.pi * 3) * 0.18 * (1 - a * 0.5)
		end)
		S.seq({
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.anim(0.35, function(a)
					st.ang = (math.pi / 2 - 0.08) * a * a
				end)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				local tip = B + UP * 2.2 + d * L
				S.shake(tip, 0.5)
				S.fx("thud", { pos = S.ground(tip), r = 4 })
				S.show("label", tip + UP * 4, { tx = "TUMP!", c = c, size = 1.3 })
				S.line(u, B + d * 2, S.ground(tip), 3, 9 * k, { knock = 20, stun = 0.6, fx = item.fx, bag = bag })
				S.warn(P, 3.5, 0.95, c)
			end },
			-- il puntino rotola sotto la sbarra e salta sul nemico
			{ 1.65, function()
				if not u.alive then
					return
				end
				local from = st.dot
				S.anim(0.85, function(a)
					st.dot = from:Lerp(P + UP * 0.9, a) + UP * (6 * 4 * a * (1 - a))
				end)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "BOING!", c = Color3.fromRGB(255, 255, 255), size = 1.1 })
				S.show("glyphs", P + UP * 4, { tx = "!!!", c = c, n = 6 })
				S.hit(u, P, 3.5, 5 * k, { knock = 8, up = 22, stun = 0.4, fx = item.fx, bag = bag })
				local from = st.dot
				S.anim(0.5, function(a)
					st.dot = from:Lerp(P + d * 5 + UP * 0.9, a) + UP * (4 * 4 * a * (1 - a))
				end)
			end },
			{ 3.1, function()
				S.fade(bar, 0.5)
				S.fade(band, 0.5)
				S.fade(dot, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			topple(ps, item)
		end,
	}
end
