-- UOVO DI DRAGO (stella D, bomb): l'uovo trema "TOC TOC...", gli si aprono crepe luminose e "CRAC!" la cima
-- salta via: ne esce un draghetto appena nato. Si guarda intorno e la prima cosa che vede e' il nemico:
-- "MAMMA!". Gli corre incontro trotterellando (cerchio d'avviso) e gli salta addosso con un ABBRACCIONE che
-- lo butta indietro; poi un altro, "MAMMAAA!". Alla fine lo guarda bene: "...NON SEI LA MAMMA", e vola da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(200, 70, 50)
	local CRACK = Color3.fromRGB(255, 190, 60)
	local HEART = Color3.fromRGB(255, 110, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local shell = cols[2] or SHELL
			local base = S.ground(spot)
			local egg = S.model(item, { height = 2.4 })
			S.place(egg, CFrame.new(base + UP * 1.2))
			S.remove(egg, 4.6)
			S.say(egg, "TOC TOC...", CRACK, 0.9)
			S.anim(1.1, function(a)
				if egg.Parent then
					S.place(egg, CFrame.new(base + UP * 1.2) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.25 * a))
				end
			end)
			for i = 1, 2 do
				S.seq({ { 0.35 * i, function()
					local cr = S.part({ size = Vector3.new(0.12, 1.4, 0.12), color = CRACK, neon = true, life = 1 })
					cr.CFrame = CFrame.new(base + UP * (1.2 + i * 0.3)) * CFrame.Angles(0, i, 0.5 * i) * CFrame.new(0, 0, -1.05)
				end } })
			end
			local baby
			local st = { pos = base, look = dir, hop = 0, walk = false }
			S.loop(function(dt, t)
				if not (baby and baby.Parent) then
					return baby == nil and S.alive(rec)
				end
				local y = (st.walk and math.abs(math.sin(t * 16)) * 0.6 or 0) + st.hop
				S.place(baby, S.face(st.pos + UP * (1.0 + y), st.look))
				return S.alive(rec)
			end, 5.5)
			local P
			-- un abbraccio: rincorsa, salto addosso, rimbalzo indietro
			local function hug(word, dmg, last)
				if not (S.alive(rec) and u.alive and baby and baby.Parent) then
					return
				end
				local t = S.enemy(u, 45)
				P = S.ground(t and G.pos(t) or (base + dir * 10))
				st.look = G.flatDir(st.pos, P)
				if st.look.Magnitude < 0.1 then
					st.look = dir
				end
				S.say(baby, word, HEART, 0.7)
				S.show("glyphs", baby, { tx = "<3", c = HEART, n = 5, mode = "orbit", dur = 0.8 })
				S.warn(P, 3.5, 0.7, HEART)
				st.walk = true
				local from = st.pos
				local near = P - st.look * 4
				S.anim(0.45, function(a)
					st.pos = S.ground(from:Lerp(near, a))
				end, function()
					st.walk = false
					local p0 = st.pos
					S.anim(0.25, function(a)
						st.pos = S.ground(p0:Lerp(P, a))
						st.hop = math.sin(a * math.pi) * 2.5
					end, function()
						st.hop = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = last and "MAMMAAA!" or "ABBRACCIONE!", c = HEART, size = 1.2 })
						S.show("confetti", P + UP * 3, { c = HEART, c2 = CRACK, n = 10 })
						S.hit(u, P, 3.5, dmg * k, { knock = 18, up = 5, stun = 0.4, fx = item.fx, bag = rec })
						local p1 = st.pos
						S.anim(0.3, function(a)
							st.pos = S.ground(p1:Lerp(P - st.look * 3.5, a))
							st.hop = math.sin(a * math.pi) * 1.5
						end, function()
							st.hop = 0
						end)
					end)
				end)
			end
			S.seq({
				{ 1.1, function()
					if not (S.alive(rec) and egg.Parent) then
						return
					end
					S.say(egg, "CRAC!", CRACK, 0.7)
					S.fx("pop", { pos = base + UP * 2, r = 2, c = CRACK })
					local top = S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 1.6), color = shell, mat = "Slate", life = 1 })
					S.fly(top, base + UP * 2.4, S.ground(base + Vector3.new(2.5, 0, 1.5)) + UP * 0.4, 0.6, 3, function()
						S.fade(top, 0.3)
					end, 2)
					baby = S.prop("dragon", "baby_dragon", { cols[1] or SHELL, CRACK }, 2)
					S.remove(baby, 5)
					S.fade(egg, 0.4)
				end },
				{ 1.4, function()
					if baby and baby.Parent then
						S.say(baby, "...?", CRACK, 0.4)
					end
				end },
				{ 1.7, function()
					hug("MAMMA!", 7, false)
				end },
				{ 2.9, function()
					hug("MAMMA! MAMMA!", 6, true)
				end },
				{ 4.2, function()
					if not (baby and baby.Parent) then
						return
					end
					S.say(baby, "...NON SEI LA MAMMA.", CRACK, 0.8)
				end },
				{ 4.9, function()
					if not (baby and baby.Parent and u.alive) then
						return
					end
					local from = st.pos
					st.look = G.flatDir(from, G.pos(u))
					if st.look.Magnitude < 0.1 then
						st.look = dir
					end
					S.anim(0.5, function(a)
						if u.alive then
							st.pos = from:Lerp(S.ground(G.pos(u)) + st.look * -1.5, a)
							st.hop = math.sin(a * math.pi) * 4
						end
					end, function()
						if baby and baby.Parent then
							S.say(baby, "MAMMA!", HEART, 0.5)
							S.fx("poof", { pos = st.pos + UP * 1.5, r = 2, c = shell })
							S.remove(baby)
						end
					end)
				end },
			})
		end,
	}
end
