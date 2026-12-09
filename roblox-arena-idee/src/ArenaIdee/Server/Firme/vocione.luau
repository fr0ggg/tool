-- VOCIONE (stella O, strike): il rimbombo che spazza via chi hai davanti resta. In piu' dal cielo cade un
-- barattolo di latta che si infila in testa al nemico come un elmetto, "TONK!", legato con un filo teso al
-- barattolo che tieni tu: il TELEFONO DI LATTA! Ti schiarisci la voce, "ehm ehm...", e ci parli dentro col
-- vocione: "PRONTOOOO?". Una palla di suono corre lungo il filo (il cerchio sotto di lui e' l'avviso), il
-- barattolo trema come una sveglia, "DRRRIIIN!", e salta via come un tappo: "BOOOONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(190, 195, 205)
	local DARK = Color3.fromRGB(40, 40, 50)
	local STRING = Color3.fromRGB(240, 230, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[2] or TIN
			local cD = item.colors[1] or DARK
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local L = 3.5
				local hat = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 2, 2), color = cT, mat = "Metal", life = L })
				local mine = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = cT, mat = "Metal", life = L })
				local wire = S.part({ size = Vector3.new(0.1, 0.1, 1), color = STRING, mat = "Fabric", life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, neon = true, transp = 1, life = L })
				-- st.y = altezza del barattolo in testa, st.buzz = quanto trema, st.ball = dove sta la palla di suono (0..1)
				local st = { y = 16, buzz = 0, ball = -1, on = true, off = false }
				local head = P + UP * 4
				S.loop(function(dt, t)
					if not (st.on and hat.Parent and u.alive and u.root) then
						return false
					end
					if not st.off then
						if e.alive then
							head = G.pos(e) + UP * 2.6
						end
						local j = Vector3.new(math.sin(t * 60) * st.buzz, 0, math.cos(t * 47) * st.buzz)
						hat.CFrame = CFrame.new(head + UP * st.y + j) * CFrame.Angles(0, 0, math.pi / 2)
					end
					local a = u.root.Position + UP * 1.5 + u.root.CFrame.LookVector * 1.2
					mine.CFrame = CFrame.lookAt(a, head) * CFrame.Angles(0, math.pi / 2, 0)
					local b = hat.Position
					local len = (b - a).Magnitude
					if len > 0.1 then
						wire.Size = Vector3.new(0.1, 0.1, len)
						wire.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, -math.sin(t * 3) * 0.1, 0)
					end
					if st.ball >= 0 then
						ball.CFrame = CFrame.new(a:Lerp(b, st.ball))
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.5, 0.6, c)
				S.anim(0.6, function(a)
					st.y = 16 * (1 - a * a)
				end)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", head + UP * 3, { tx = "TONK!", c = cT, size = 1 })
						S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
						S.say(u.model, "ehm ehm...", Color3.new(1, 1, 1), 0.5)
						if e.alive then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 4.5, 1.2, c)
					end },
					{ 1.1, function()
						S.say(u.model, "PRONTOOOO?", cD, 0.8)
						ball.Transparency = 0.1
						S.anim(0.5, function(a)
							st.ball = a
							ball.Size = Vector3.new(1, 1, 1) * (1.2 + 0.6 * math.sin(a * math.pi * 4))
						end, function()
							ball.Transparency = 1
							st.ball = -1
						end)
					end },
					{ 1.6, function()
						st.buzz = 0.35
						S.show("label", head + UP * 4, { tx = "DRRRIIIN!", c = c, size = 1 })
						S.show("glyphs", head, { tx = "))", c = c, n = 6, mode = "burst" })
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.buzz = 0
						st.off = true
						S.show("label", P + UP * 9, { tx = "BOOOONG!", c = cD, size = 1.5 })
						S.show("ring", P + UP * 3, { c = c, r = 8 })
						S.shake(P, 1.2)
						local _, list = S.hit(u, P, 4.5, 9 * k, { knock = 14, up = 10, stun = 0.8, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.show("glyphs", list[i].u, { tx = "@", c = c, n = 5, mode = "orbit" })
						end
						S.fly(hat, hat.Position, hat.Position + UP * 10 + Vector3.new(4, 0, 2), 0.7, 4, function()
							S.fade(hat, 0.2)
						end, 3)
						S.fade(wire, 0.4)
					end },
					{ 2.6, function()
						S.fade(mine, 0.3)
					end },
					{ 3.3, function()
						st.on = false
					end },
				})
			end, "vocione")
		end,
	}
end
