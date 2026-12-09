-- VALIGIA STRACOLMA (stella P, bomb): la valigia che scoppia spargendo vestiti resta. In piu' davanti a te ne
-- compare un'altra che non si chiude: trema, "NON CI STA...", e "SBONG!" il coperchio salta e ne schizza fuori
-- un cuscino da viaggio a ferro di cavallo che atterra attorno al nemico (il cerchio e' l'avviso), "PRESO!".
-- Poi il cuscino si gonfia da solo, "FSSSS...", lo stringe sempre di piu' e alla fine scoppia: "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NB = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or Color3.fromRGB(220, 50, 50)
				local cY = item.colors[2] or Color3.fromRGB(255, 210, 60)
				local c = G.fxColor(item.fx, cY)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.4
				local O = S.ground(G.pos(u)) + d * 4
				local box = S.part({ size = Vector3.new(3, 1.4, 2), color = cR, cf = S.face(O + UP * 0.7, d), life = L })
				local lid = S.part({ size = Vector3.new(3, 0.4, 2), color = cR, life = L })
				local balls = {}
				for i = 1, NB do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cY, mat = "Fabric", transp = 1, life = L })
				end
				-- st.lid: angolo del coperchio; st.at: centro del cuscino; st.puff: quanto e' gonfio
				local st = { lid = 0, at = O + UP * 1.5, puff = 0, show = false, shake = 0 }
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					local cf = S.face(O + UP * 0.7, d) * CFrame.new(math.sin(t * 50) * 0.1 * st.shake, 0, 0)
					box.CFrame = cf
					lid.CFrame = cf * CFrame.new(0, 0.9, 1) * CFrame.Angles(-st.lid, 0, 0) * CFrame.new(0, 0.2 + 0.25 * st.shake, -1)
					local R = 1.6 + 0.5 * st.puff
					local sz = 1.3 + 1.4 * st.puff
					for i = 1, NB do
						-- ferro di cavallo: 270 gradi, aperto verso di te
						local a = math.rad(-135 + 270 * (i - 1) / (NB - 1))
						local off = (d * math.cos(a) + Vector3.new(-d.Z, 0, d.X) * math.sin(a)) * R
						balls[i].Size = Vector3.new(sz, sz, sz)
						balls[i].CFrame = CFrame.new(st.at + off)
						balls[i].Transparency = st.show and 0 or 1
					end
					return S.alive(rec)
				end, L)
				S.say(box, "NON CI STA...", cY, 0.6)
				st.shake = 1
				S.warn(P, 3.4, 1.0, c)
				S.seq({
					{ 0.45, function()
						st.shake = 0
						S.show("label", O + UP * 3, { tx = "SBONG!", c = cR, size = 1 })
						S.show("props", O + UP * 1.5, { c = cY, n = 6, mode = "cube" })
						S.anim(0.2, function(a)
							st.lid = 2.2 * S.ease.back(a)
						end)
						st.show = true
						local from = O + UP * 1.5
						S.anim(0.55, function(a)
							st.at = from:Lerp(P + UP * 2, a) + UP * math.sin(a * math.pi) * 7
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5.5, { tx = "PRESO!", c = cY, size = 1 })
						S.hit(u, P, 3.4, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						S.say(P + UP * 4, "FSSSS...", Color3.new(1, 1, 1), 1)
						S.warn(P, 3.8, 1.2, c)
						S.anim(1.15, function(a)
							st.puff = a
						end)
					end },
					{ 1.6, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, 3.6, 3 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
						end
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.show = false
						S.show("label", P + UP * 7, { tx = "POP!", c = cY, size = 1.5 })
						S.show("confetti", P + UP * 2, { c = cY, c2 = cR, n = 16 })
						S.fx("pop", { c = cY, pos = P + UP * 2, r = 5 })
						S.hit(u, P, 4.2, 8 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.fade(box, 0.4)
						S.fade(lid, 0.4)
					end },
				})
			end, "valigia_stracolma")
		end,
	}
end
