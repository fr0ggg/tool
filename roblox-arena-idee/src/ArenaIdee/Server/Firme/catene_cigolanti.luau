-- CATENE CIGOLANTI (stella L, trap): le catene che sferragliano e incatenano restano a terra. In piu'
-- sotto il nemico spunta dal prato una vecchia GIOSTRA A CATENE arrugginita: palo, tettuccio a spicchi e
-- quattro catene coi seggiolini che cigolano "CIIIK... CIIIK..." (il cerchio e' l'avviso). "SI PARTE!":
-- un seggiolino lo acchiappa, la giostra gira sempre piu' forte e le catene si allargano, "CLANK! CLANK!",
-- finche' al "WIIIII!" lo lanciano lontano come un sassolino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(110, 110, 120)
	local RUST = Color3.fromRGB(150, 80, 40)
	local GHOST = Color3.fromRGB(150, 220, 255)
	local STRIPES = { Color3.fromRGB(230, 70, 70), Color3.fromRGB(245, 235, 220) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or IRON
			local cR = item.colors[2] or RUST
			local c = G.fxColor(item.fx, item.colors[3] or GHOST)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.2
				local H = 9
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.6, 0.6), color = cR, mat = "Metal", life = L })
				local roof = {}
				for i = 1, 2 do
					roof[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5 + i * 0.3, 7.5 - i * 2.6, 7.5 - i * 2.6), color = STRIPES[i], life = L })
				end
				local chains, seats = {}, {}
				for i = 1, 4 do
					chains[i] = S.part({ size = Vector3.new(0.18, 1, 0.18), color = cI, mat = "Metal", life = L })
					seats[i] = S.part({ size = Vector3.new(1.2, 0.3, 1.1), color = STRIPES[1 + i % 2], life = L })
				end
				local st = { rise = 0, ang = 0, spd = 0.6, swing = 0.05 }
				S.loop(function(dt, t)
					if not pole.Parent then
						return false
					end
					st.ang = st.ang + st.spd * (dt or 0.03)
					local top = P + UP * (H * st.rise)
					pole.CFrame = CFrame.new(P + UP * (H * st.rise - H / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 2 do
						roof[i].CFrame = CFrame.new(top + UP * (0.25 + (i - 1) * 0.5)) * CFrame.Angles(0, st.ang, math.pi / 2)
					end
					for i = 1, 4 do
						local a = st.ang + i * math.pi / 2
						local o = Vector3.new(math.cos(a), 0, math.sin(a))
						local hang = top + o * 3.2
						local len = 5.5 * st.rise
						local seat = hang + o * (math.sin(st.swing) * len) - UP * (math.cos(st.swing) * len)
						chains[i].Size = Vector3.new(0.18, math.max(0.2, len), 0.18)
						chains[i].CFrame = CFrame.lookAt((hang + seat) / 2, seat) * CFrame.Angles(math.pi / 2, 0, 0)
						seats[i].CFrame = CFrame.lookAt(seat, seat + Vector3.new(-o.Z, 0, o.X))
					end
					return true
				end, L)
				S.anim(0.4, function(a)
					st.rise = S.ease.back(a)
				end)
				S.fx("uproot", { pos = P, r = 3 })
				S.warn(P, 4.5, 0.8, c)
				S.say(P + UP * 11, "CIIIK... CIIIK...", c, 0.8)
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "SI PARTE!", c = c, size = 1.1 })
						local _, list = S.hit(u, P, 4.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1.4, 1, u)
						end
						S.warn(P, 6.5, 0.55, c)
						S.anim(1.6, function(a)
							st.spd = 0.6 + 9 * a
							st.swing = 0.05 + 0.95 * a
						end)
					end },
					{ 1.35, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 8, { tx = "CLANK!", c = cI, size = 0.9 })
							S.hit(u, P, 6.5, 3 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
							S.warn(P, 7, 0.55, c)
						end
					end },
					{ 1.9, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 8, { tx = "CLANK!", c = cI, size = 1.1 })
							S.hit(u, P, 7, 3 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
							S.warn(P, 7.5, 0.6, Color3.fromRGB(255, 220, 90))
							S.say(P + UP * 11, "TENETEVI FORTE!", c, 0.6)
						end
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "WIIIII!", c = c, size = 1.4 })
						S.fx("blast", { c = c, pos = P + UP, r = 7.5 })
						S.hit(u, P, 7.5, 6 * k, { knock = 34, up = 16, fx = item.fx, bag = rec })
						st.spd = 2
					end },
					{ 2.8, function()
						st.swing = 0.1
						S.fade(pole, 0.35)
						for i = 1, 2 do
							S.fade(roof[i], 0.35)
						end
						for i = 1, 4 do
							S.fade(chains[i], 0.3)
							S.fade(seats[i], 0.3)
						end
					end },
				})
			end, "catene giostra")
		end,
	}
end
