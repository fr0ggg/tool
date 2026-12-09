-- TRAPPOLA PER TOPI (stella G, trap): le trappoline si posano come sempre. In piu' arriva la TRAPPOLA
-- SALTERINA: una trappola gigante col formaggio, la molla gia' tirata, che saltella verso il nemico
-- battendo i denti ("CLAC! CLAC!"). Arrivata sul cerchio scatta: "SNAP!" e lo blocca. Poi la molla
-- fa da catapulta: la barra si rialza di colpo e lo lancia in aria ("BOING!"), e la trappola si sbriciola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(200, 160, 105)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local CHEESE = Color3.fromRGB(255, 205, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local c = G.fxColor(item.fx, item.colors[2] or STEEL)
			local R = 4 * sz
			local st = { pos = S.ground(G.pos(u) + dir * 4), face = dir }
			local base = S.part({ size = Vector3.new(4.6, 0.5, 3) * sz, color = item.colors[1] or WOOD, mat = "Wood", life = 4.5 })
			local cheese = S.part({ shape = "Wedge", size = Vector3.new(1, 0.9, 1.1) * sz, color = CHEESE, life = 4.5 })
			local bar = S.lid(base, { size = Vector3.new(4.4, 0.3, 0.3) * sz, pos = Vector3.new(0, 0.4, 1.3) * sz,
				hinge = Vector3.new(0, 0, -1.3) * sz, color = c, mat = "Metal" })
			local function put(h)
				if base.Parent then
					base.CFrame = S.face(st.pos + UP * (0.25 * sz + (h or 0)), st.face)
					cheese.CFrame = base.CFrame * CFrame.new(0, 0.7 * sz, 0)
				end
			end
			put()
			bar:open(0.3, 175)
			S.seq({
				-- mira bloccata: saltella verso il nemico
				{ 0.25, function()
					if not (S.alive(rec) and u.alive and base.Parent) then
						return
					end
					local e = S.enemy(u, 60)
					local P = e and S.ground(G.pos(e)) or S.ground(st.pos + dir * 16)
					st.P = P
					st.face = G.flatDir(st.pos, P)
					S.warn(P, R, 1.25, c)
					local from = st.pos
					for i = 1, 3 do
						G.after((i - 1) * 0.36, function()
							if not (base.Parent and S.alive(rec)) then
								return
							end
							local a0, a1 = from:Lerp(P, (i - 1) / 3), from:Lerp(P, i / 3)
							bar:close(0.08)
							G.after(0.12, function()
								bar:open(0.15, 175)
							end, "trappola")
							S.say(base, "CLAC!", c, 0.3)
							S.anim(0.32, function(a)
								st.pos = a0:Lerp(a1, a)
								put(3 * 4 * a * (1 - a))
							end)
						end, "trappola")
					end
				end },
				-- SNAP!
				{ 1.5, function()
					local P = st.P
					if not (P and S.alive(rec) and u.alive and base.Parent) then
						return
					end
					st.pos = P
					put()
					bar:close(0.06)
					S.show("label", P + UP * 5, { tx = "SNAP!", c = c, size = 1.3 })
					S.shake(P, 0.8)
					S.hit(u, P, R, 6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
					S.warn(P, R, 0.7, CHEESE)
				end },
				-- la molla fa da catapulta
				{ 2.2, function()
					local P = st.P
					if not (P and S.alive(rec) and u.alive and base.Parent) then
						return
					end
					bar:open(0.1, 150)
					S.show("label", P + UP * 6, { tx = "BOING!", c = CHEESE, size = 1.2 })
					S.fx("jump", { c = c, pos = P })
					S.hit(u, P, R, 6 * k, { knock = 40, up = 55, fx = item.fx, bag = rec })
					S.fly(cheese, cheese.Position, cheese.Position + UP * 9 + st.face * 6, 0.6, 3, nil, 2)
				end },
				{ 3.0, function()
					if base.Parent then
						S.fx("poof", { c = WOOD, pos = st.pos, r = 3 })
						S.fade(base, 0.5)
						S.fade(cheese, 0.5)
					end
				end },
			})
		end,
	}
end
