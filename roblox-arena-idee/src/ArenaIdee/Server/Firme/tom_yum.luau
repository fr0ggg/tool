-- TOM YUM (stella T, aura): piccante e acida, ti fa correre come il vento e pizzica chi ti sta vicino, come
-- sempre (ma niente fuoco). In piu' attorno al nemico comincia la SFIDA DEI SAPORI: un peperoncino rosso e
-- uno spicchio di lime gli girano attorno in versi opposti, "PICCANTE!" contro "ASPRO!", sempre piu' veloci,
-- e a ogni incrocio lui fa una smorfia (il cerchio e' l'avviso). Alla fine si scontrano proprio davanti a
-- lui: "HOT! E ASPRO!", e lo scoppio di sapore lo fa saltare via con le lacrime agli occhi dalle risate.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHILI = Color3.fromRGB(220, 40, 30)
	local STEM = Color3.fromRGB(60, 140, 50)
	local LIME = Color3.fromRGB(150, 210, 60)
	local PULP = Color3.fromRGB(215, 240, 150)

	local function cool(item)
		local c = {}
		for key, v in pairs(item) do
			c[key] = v
		end
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		c.fx = fx
		return c
	end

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
			local soft = cool(item)
			pcall(S.base, u, soft, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				if not e then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[2] or CHILI
				local c = G.fxColor(soft.fx, cR)
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.4
				local chili = S.part({ size = Vector3.new(0.9, 0.9, 3), color = cR, life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cR, life = L })
				local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.4, 0.4), color = STEM, life = L })
				local lime = S.part({ size = Vector3.new(2.4, 1.4, 0.7), color = LIME, life = L })
				local pulp = S.part({ size = Vector3.new(2.1, 1.1, 0.75), color = PULP, life = L })
				-- a: angolo del giro; r: raggio; w: velocita'; clash: avvicinamento finale
				local st = { a = 0, r = 4.5, w = 3, clash = 0 }
				S.loop(function(dt, t)
					if not chili.Parent then
						return false
					end
					st.a = st.a + dt * st.w
					local r = st.r * (1 - st.clash)
					local front = P - d * 1.5 * st.clash
					local pc = front + Vector3.new(math.cos(st.a), 0, math.sin(st.a)) * r + UP * (3 + math.sin(t * 9) * 0.4)
					local pl = front + Vector3.new(math.cos(-st.a + math.pi), 0, math.sin(-st.a + math.pi)) * r + UP * (3 + math.cos(t * 9) * 0.4)
					local tang = Vector3.new(-math.sin(st.a), 0, math.cos(st.a))
					local cf = CFrame.lookAt(pc, pc + tang) * CFrame.Angles(0, 0, t * 4)
					chili.CFrame = cf
					tip.CFrame = cf * CFrame.new(0, 0, -1.5)
					stem.CFrame = cf * CFrame.new(0, 0, 1.8) * CFrame.Angles(0, math.pi / 2, 0)
					local lcf = CFrame.lookAt(pl, pl + G.flatDir(pl, P)) * CFrame.Angles(0, t * 5, 0)
					lime.CFrame = lcf
					pulp.CFrame = lcf * CFrame.new(0, 0.1, 0)
					return S.alive(rec)
				end, L)
				S.say(chili, "PICCANTE!", cR, 0.6)
				S.say(lime, "ASPRO!", LIME, 0.6)
				S.warn(P, 4.8, 1.0, c)
				local function cross(tx, dmg, opts)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5.5, { tx = tx, c = (dmg % 2 == 0) and LIME or cR, size = 1 })
					opts.fx = soft.fx
					opts.bag = rec
					S.hit(u, P, 4.8, dmg * k, opts)
				end
				S.anim(1.6, function(a)
					st.w = 3 + 9 * a
				end)
				S.seq({
					{ 1.0, function()
						cross("SMORFIA!", 3, { knock = 4, slow = 1 })
						if e.alive and (G.pos(e) - P).Magnitude < 6 then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 4.8, 0.6, c)
					end },
					{ 1.6, function()
						cross("HOT!", 4, { knock = 4, up = 6 })
						S.warn(P, 5.5, 0.8, c)
					end },
					{ 1.9, function()
						S.anim(0.5, function(a)
							st.clash = S.ease.inOut(a)
						end)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "HOT! E ASPRO!", c = cR, size = 1.4 })
						S.show("props", P - d * 1.5 + UP * 3, { c = cR, c2 = LIME, mode = "ball", n = 10, r = 4 })
						S.show("ring", P + UP * 0.5, { c = LIME, r = 6, dur = 0.4 })
						local _, list = S.hit(u, P, 5.5, 8 * k, { knock = 24, up = 12, fx = soft.fx, bag = rec })
						for _, o in ipairs(list or {}) do
							S.show("glyphs", o.u, { tx = "!", c = cR, n = 4, mode = "burst", dur = 0.8 })
						end
						for _, p in ipairs({ chili, tip, stem, lime, pulp }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "tom yum")
		end,
	}
end
