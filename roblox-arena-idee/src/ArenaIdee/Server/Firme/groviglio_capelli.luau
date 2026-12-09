-- GROVIGLIO DI CAPELLI (stella N, trap): il groviglio che lega le gambe resta. In piu' davanti a te spunta
-- la grata di uno scarico e ne salta fuori GROVIGLIO, una pallina pelosa con due occhioni: "BLUB! CIAO!".
-- Rotola come un cespuglio del deserto fino al nemico e gli si attorciglia alle caviglie ("AGGROVIGLIATO!"),
-- poi "TIRA!": lo trascina verso lo scarico, che fa "GLU GLU..." e sputa un geyser di bolle: "BLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAIR = Color3.fromRGB(95, 60, 35)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local SOAP = Color3.fromRGB(170, 225, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cH = item.colors[1] or HAIR
			local c = G.fxColor(item.fx, SOAP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 15))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local D = S.ground(me + d * 4)
				local L = 3.8
				local grate = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3.4, 3.4), color = STEEL, mat = "Metal", life = L })
				grate.CFrame = CFrame.new(D + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cH, mat = "Fabric", life = L })
				local eyes, pupils = {}, {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = WHITE, life = L })
					pupils[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.new(0, 0, 0), life = L })
				end
				local tuft = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.25, 0.25), color = cH, life = L })
				local rings = {}
				for i = 1, 3 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.1, 0.1), color = cH, transp = 0.3, mat = "Fabric", life = L })
				end
				local st = { pos = D - UP * 1.2, roll = 0, look = d, wrap = 0, at = P }
				S.loop(function(dt, t)
					if not ball.Parent then
						return false
					end
					local cf = S.face(st.pos, st.look)
					ball.CFrame = cf * CFrame.Angles(st.roll, 0, 0)
					for i = 1, 2 do
						local s = (i == 1) and -0.45 or 0.45
						eyes[i].CFrame = cf * CFrame.new(s, 0.35, -0.85)
						pupils[i].CFrame = cf * CFrame.new(s + math.sin(t * 7) * 0.08, 0.35, -1.2)
					end
					tuft.CFrame = cf * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.pi / 2 + math.sin(t * 9) * 0.4)
					for i = 1, 3 do
						local r = 2.6 * st.wrap
						rings[i].Size = Vector3.new(0.3, r + 0.1, r + 0.1)
						rings[i].CFrame = CFrame.new(st.at + UP * (0.5 + i * 0.6)) * CFrame.Angles(0, t * 3 + i, math.pi / 2)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.pos = D + UP * (-1.2 + 2.4 * S.ease.back(a))
				end)
				S.say(D + UP * 3.5, "BLUB! CIAO!", cH, 0.7)
				S.seq({
					{ 0.4, function()
						S.warn(P, 3.5, 0.8, c)
						S.warn(D:Lerp(P, 0.5), 2, 0.6, c)
						local from = st.pos
						S.anim(0.8, function(a)
							st.pos = from:Lerp(P + UP * 1.2, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 1.5
							st.roll = st.roll - 0.35
						end)
					end },
					{ 1.2, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = "AGGROVIGLIATO!", c = cH, size = 1 })
						S.anim(0.3, function(a)
							st.wrap = a
						end)
						local _, list = S.hit(u, P, 3.5, 4 * k, { knock = 2, slow = 2, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 0.9)
						end
					end },
					{ 1.35, function()
						S.say(ball, "TIRA!", cH, 0.6)
						S.warn(P, 4.5, 0.7, c)
						S.show("ring", D, { c = c, r = 2.5, n = 2 })
					end },
					{ 2.05, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = "SLURP!", c = c, size = 1 })
						-- il colpo parte da dietro il nemico: lo spinge verso lo scarico
						S.hit(u, P + d * 2.5, 4.5, 5 * k, { knock = 26, fx = item.fx, bag = rec })
						st.wrap = 0
						local from = st.pos
						S.anim(0.4, function(a)
							st.pos = from:Lerp(D + UP * 1.2, a) + UP * math.sin(a * math.pi) * 2
							st.roll = st.roll + 0.35
						end)
					end },
					{ 2.1, function()
						S.say(grate, "GLU GLU...", c, 0.6)
						S.warn(D, 5.5, 0.75, c)
					end },
					{ 2.8, function()
						S.show("label", D + UP * 6, { tx = "BLOP!", c = c, size = 1.3 })
						S.fx("geyser", { c = c, pos = D, r = 4 })
						S.show("props", D + UP * 2, { c = c, n = 10, mode = "ball" })
						if u.alive then
							S.hit(u, D, 5.5, 7 * k, { knock = 8, up = 14, fx = item.fx, bag = rec })
						end
						S.say(ball, "TORNO NELLO SCARICO!", cH, 0.6)
						local from = st.pos
						S.anim(0.4, function(a)
							st.pos = from - UP * 2.5 * a
						end, function()
							S.fade(grate, 0.3)
						end)
					end },
				})
			end, "groviglio")
		end,
	}
end
