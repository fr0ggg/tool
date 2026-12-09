-- CIAO (stella E, lancio): sopra di te spunta una manona di gommapiuma che saluta "CIAO!" agitandosi
-- tre volte a destra e a sinistra; intanto sotto il nemico si accende il cerchio. Poi parte a dita
-- aperte, gli molla un cinque in faccia ("CINQUE!", lo fa girare su se stesso) e torna da te
-- continuando a salutare "CIAO CIAO!": chi incrocia sulla strada del ritorno prende un buffetto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(255, 205, 60)
	local CUFF = Color3.fromRGB(240, 240, 245)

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
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or FOAM)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			-- la manona: palmo, quattro dita aperte, pollice e polsino
			local parts = {}
			local function add(size, off, col)
				parts[#parts + 1] = { p = S.part({ size = size * sz, color = col or c, mat = "Fabric", life = 4.5 }), off = off * sz }
			end
			add(Vector3.new(2.6, 2.8, 0.8), Vector3.new(0, 0, 0))
			for i = 1, 4 do
				add(Vector3.new(0.55, 1.7, 0.6), Vector3.new(-1.05 + (i - 1) * 0.7, 2.2, 0))
			end
			add(Vector3.new(1.4, 0.55, 0.6), Vector3.new(-1.8, 0.2, 0))
			add(Vector3.new(2.8, 0.9, 1), Vector3.new(0, -1.8, 0), item.colors[2] or CUFF)
			local function put(cf)
				for i = 1, #parts do
					if parts[i].p.Parent then
						parts[i].p.CFrame = cf * CFrame.new(parts[i].off)
					end
				end
			end
			local face = dir or S.dir(u)
			-- 1) il saluto: tre oscillazioni sopra la testa (0,9 s)
			S.say(u.model, "CIAO!", c, 1)
			S.show("glyphs", u, { tx = "~", c = c, n = 3, mode = "rise", dur = 0.8 })
			S.anim(0.9, function(a)
				if u.alive and u.root then
					local base = S.face(G.pos(u) + UP * 6 * sz, face)
					put(base * CFrame.Angles(0, 0, math.sin(a * math.pi * 6) * 0.6))
				end
			end)
			local target, lock
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					target = S.enemy(u, 45)
					lock = target and S.ground(G.pos(target)) or S.front(u, 16)
					S.warn(lock, 3.5, 0.9, c)
				end },
				-- 2) parte a dita aperte e molla il cinque
				{ 0.9, function()
					if not (S.alive(rec) and u.alive and lock) then
						return
					end
					local from = G.pos(u) + UP * 6 * sz
					local goal = lock + UP * 3
					local d = G.flatDir(from, goal)
					S.anim(0.3, function(a)
						put(S.face(from:Lerp(goal, a), d) * CFrame.Angles(-a * 1.4, 0, 0))
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", goal + UP * 2, { tx = "CINQUE!", c = c, size = 1.2 })
						S.fx("pop", { pos = goal, r = 3, c = c })
						local n, list = S.hit(u, lock, 3.5, 9 * k, { knock = 50, fx = item.fx, bag = rec })
						local seen = {}
						for i = 1, #list do
							seen[list[i].u] = true
							S.status(list[i].u, "confuse", 1, 1, u)
							S.show("glyphs", list[i].u, { tx = "*", c = CUFF, n = 4, mode = "orbit" })
						end
						if n == 0 then
							S.say(goal, "MANCATO...", c, 0.7)
						end
						-- 3) torna da te salutando, buffetto a chi incrocia
						local last = goal
						S.anim(0.8, function(a)
							if not (u.alive and u.root) then
								return
							end
							local p = goal:Lerp(G.pos(u) + UP * 6 * sz, S.ease.inOut(a))
							put(S.face(p, face) * CFrame.Angles(0, 0, math.sin(a * math.pi * 8) * 0.5))
							if a > 0.15 then
								S.sweep(u, last, p, 1.5, 3 * k, { knock = 20, bag = rec }, seen)
							end
							last = p
						end, function()
							if u.alive then
								S.say(u.model, "CIAO CIAO!", c, 0.9)
							end
							for i = 1, #parts do
								S.fade(parts[i].p, 0.6)
							end
						end)
					end)
				end },
			})
		end,
	}
end
