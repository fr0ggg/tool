-- UOVO DI DRAGO (stella D): l'uovo trema "TOC TOC...", gli si aprono crepe luminose e "CRAC!" la cima salta
-- via: ne esce un draghetto con il raffreddore. Annusa l'aria verso il nemico ("ETC... ETC...", ventaglio
-- d'avviso) e "ETCIU'!" starnutisce una vampata; poi ancora una volta. Alla fine il guscio rotto vola sulla
-- tua testa e diventa un ELMO: finche' non prendi il primo colpo sei piu' corazzato, poi si spacca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(200, 70, 50)
	local CRACK = Color3.fromRGB(255, 190, 60)
	local FIRE = Color3.fromRGB(255, 110, 30)

	local function helmet(u, color)
		if not (u and u.alive and u.root) then
			return
		end
		local cap = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.6, 2.2), color = color, mat = "Slate", life = 6 })
		local spike = S.part({ size = Vector3.new(0.3, 0.7, 0.3), color = CRACK, neon = true, life = 6 })
		G.buff(u, "armor", 0.5, 5)
		S.say(u.model, "ELMO!", CRACK, 0.8)
		local hp0 = G.getHp(u)
		S.loop(function(dt, t)
			if not (u.alive and u.root and cap.Parent) then
				S.remove(cap)
				S.remove(spike)
				return false
			end
			cap.CFrame = u.root.CFrame * CFrame.new(0, 2.6, 0)
			spike.CFrame = u.root.CFrame * CFrame.new(0, 3.5, 0)
			local hp = G.getHp(u)
			if hp < hp0 - 0.5 or t > 5 then
				-- primo colpo: l'elmo si spacca (e la corazza se ne va)
				for i = #u.buffs, 1, -1 do
					if u.buffs[i].stat == "armor" then
						u.buffs[i].t = G.now()
					end
				end
				S.fx("poof", { pos = cap.Position, r = 1.5, c = color })
				S.show("props", cap.Position, { c = color, n = 6, mode = "wedge" })
				if t <= 5 then
					S.say(cap.Position + UP, "CRACK!", CRACK, 0.7)
				end
				S.remove(cap)
				S.remove(spike)
				return false
			end
			hp0 = math.max(hp0, hp)
			return true
		end, 6)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7
			rec.expires = G.now() + 7
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local shell = cols[2] or SHELL
			local c = G.fxColor(item.fx, FIRE)
			local base = S.ground(spot)
			local egg = S.model(item, { height = 2.4 })
			S.place(egg, CFrame.new(base + UP * 1.2))
			S.remove(egg, 4.6)
			S.say(egg, "TOC TOC...", CRACK, 0.9)
			-- tremolio e crepe
			S.anim(1.1, function(a)
				if egg.Parent then
					S.place(egg, CFrame.new(base + UP * 1.2) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.25 * a))
				end
			end)
			for i = 1, 2 do
				S.seq({ { 0.35 * i, function()
					local cr = S.part({ size = Vector3.new(0.12, 1.4, 0.12), color = CRACK, neon = true, life = 1 })
					cr.CFrame = CFrame.new(base + UP * (1.2 + i * 0.3) + Vector3.new(0, 0, 0)) * CFrame.Angles(0, i, 0.5 * i) * CFrame.new(0, 0, -1.05)
				end } })
			end
			local baby
			local function sneeze(word)
				if not (S.alive(rec) and u and u.alive and baby and baby.Parent) then
					return
				end
				local from = base + UP * 2
				local t = S.enemy(u, 45)
				local d = t and G.flatDir(from, G.pos(t)) or (dir or S.dir(u))
				local range = 14 * math.clamp(item.size or 1, 0.8, 1.4)
				S.place(baby, S.face(base + UP * 1.6, d))
				S.say(baby, word, CRACK, 0.6)
				for i = 1, 3 do
					S.warn(S.ground(from + d * (range * i / 3.5)), 1.4 + i * 0.7, 0.6, c)
				end
				S.seq({ { 0.6, function()
					if not (S.alive(rec) and u.alive and baby.Parent) then
						return
					end
					S.say(baby, "ETCIU'!", FIRE, 0.7)
					S.fx("cone", { c = c, dir = d, from = from, range = range })
					S.fx("muzzle", { pos = from + d, c = c })
					local n = S.cone(u, from, d, range, 50, 9 * k, { knock = 25, fx = item.fx, bag = rec })
					if n > 0 then
						S.show("label", from + d * (range * 0.6) + UP * 3, { tx = "SALUTE!", c = FIRE })
					end
				end } })
			end
			S.seq({
				{ 1.1, function()
					if not (S.alive(rec) and egg.Parent) then
						return
					end
					-- schiusa: la cima vola via, esce il draghetto
					S.say(egg, "CRAC!", CRACK, 0.7)
					S.fx("pop", { pos = base + UP * 2, r = 2, c = CRACK })
					local top = S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 1.6), color = shell, mat = "Slate", life = 1 })
					S.fly(top, base + UP * 2.4, S.ground(base + Vector3.new(2.5, 0, 1.5)) + UP * 0.4, 0.6, 3, function()
						S.fade(top, 0.3)
					end, 2)
					baby = S.prop("dragon", "baby_dragon", { cols[1] or SHELL, CRACK }, 2)
					S.remove(baby, 3.5)
					S.anim(0.4, function(a)
						if baby.Parent then
							S.place(baby, CFrame.new(base + UP * (0.2 + 1.4 * S.ease.back(a))))
						end
					end)
				end },
				{ 1.6, function()
					sneeze("ETC... ETC...")
				end },
				{ 2.9, function()
					sneeze("ETC...")
				end },
				{ 4.2, function()
					if baby and baby.Parent then
						S.say(baby, "CIAO!", CRACK, 0.6)
						S.fx("poof", { pos = base + UP * 2, r = 2, c = shell })
						S.remove(baby)
					end
					if not (u and u.alive) then
						return
					end
					-- il guscio vola sulla tua testa
					local fly = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.6, 2.2), color = shell, mat = "Slate", life = 1 })
					S.fly(fly, base + UP * 1.4, G.pos(u) + UP * 2.6, 0.5, 4, function()
						S.remove(fly)
						helmet(u, shell)
					end, 1)
					if egg.Parent then
						S.fade(egg, 0.3)
					end
				end },
			})
		end,
	}
end
