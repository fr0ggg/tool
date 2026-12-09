-- MASCELLA SCOLPITA (stella D): lo scudo normale si accende, e in piu' ti spunta una mascella squadrata
-- come un mattone ("MMMH." a bocca chiusa). Ogni colpo che lo scudo para rimbalza sul mento con un
-- "TONK!" e la mascella si carica (si lucida un po' di piu'). Dopo qualche secondo fai un gran
-- sorriso: denti bianchi che brillano, cono d'avviso davanti, poi "PLING!" e un lampo che acceca chi
-- guarda. Piu' TONK hai incassato, piu' forte e' lo scintillio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(235, 190, 150)
	local TEETH = Color3.fromRGB(255, 255, 250)
	local SHINE = Color3.fromRGB(255, 250, 190)

	return {
		onUse = function(ps, item)
			local u = ps and ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local skin = item.colors[1] or SKIN
			local shine = G.fxColor(item.fx, SHINE)
			local sh = u.shield
			local lastHp = sh and sh.hp or 0
			local tonks = 0
			local bump = 0
			local smile = 0
			local jaw = S.part({ size = Vector3.new(1.9, 0.9, 1.3), color = skin, mat = "Brick", life = 6.5 })
			local chin = S.part({ size = Vector3.new(1.3, 0.5, 0.9), color = skin, mat = "Brick", life = 6.5 })
			local teeth = S.part({ size = Vector3.new(1.2, 0.25, 0.1), color = TEETH, neon = true, transp = 1, life = 6.5 })
			S.say(u.model, "MMMH.", skin, 0.9)
			S.loop(function(dt)
				if not (u.alive and u.root and jaw.Parent) then
					return false
				end
				bump = math.max(0, bump - dt * 4)
				local cf = u.root.CFrame * CFrame.new(0, 1.05 - bump * 0.3, -0.55 - bump * 0.4)
				jaw.CFrame = cf
				chin.CFrame = cf * CFrame.new(0, -0.55, -0.15)
				teeth.CFrame = cf * CFrame.new(0, 0.1 + smile * 0.1, -0.7)
				teeth.Transparency = 1 - smile
				-- ogni colpo parato dallo scudo: TONK sul mento
				local cur = u.shield
				if cur and cur == sh and cur.hp < lastHp then
					tonks = tonks + 1
					bump = 1
					S.show("label", jaw.Position + UP * 2, { tx = "TONK!", c = skin })
					S.show("sparkle", jaw, { c = shine, n = 3 })
					jaw.Color = skin:Lerp(SHINE, math.min(0.6, tonks * 0.15))
				end
				lastHp = cur and cur.hp or 0
				return true
			end, 6.5)

			S.seq({
				{ 4.0, function()
					if not (u.alive and u.root) then
						return
					end
					-- il sorriso: mira bloccata, avviso a cono
					local d = S.dir(u, ps.aim)
					local from = G.pos(u)
					for i = 1, 3 do
						S.warn(S.ground(from + d * (i * 4)), 1.5 + i * 1.2, 0.7, shine)
					end
					S.say(u.model, "*SORRISO*", TEETH, 0.8)
					S.anim(0.5, function(a)
						smile = a
					end)
					G.after(0.7, function()
						if not (u.alive and u.root) then
							return
						end
						local power = math.min(4, tonks)
						S.show("label", jaw.Position + UP * 2.5, { tx = "PLING!", c = shine, size = 1 + power * 0.15 })
						S.show("sparkle", jaw, { c = shine, n = 10 + power * 3 })
						S.show("flash", from + d * 6, { c = shine, r = 14 })
						S.fx("cone", { c = shine, dir = d, from = from, range = 13 })
						local n = S.cone(u, from, d, 13, 70, (6 + power * 2) * k, { knock = 15, fx = item.fx, bag = bag })
						if n > 0 then
							local list = S.targets(u.team, from + d * 6, 7)
							for i = 1, #list do
								S.status(list[i].u, "confuse", 1.2, 1, u)
							end
						end
					end, "firma")
				end },
				{ 5.6, function()
					S.anim(0.4, function(a)
						smile = 1 - a
					end)
					S.fade(jaw, 0.8)
					S.fade(chin, 0.8)
				end },
			})
		end,
	}
end
