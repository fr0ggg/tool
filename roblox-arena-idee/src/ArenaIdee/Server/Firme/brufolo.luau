-- BRUFOLO (stella E, bomba): "OH NO..." ti spunta in fronte un brufolo che si gonfia, pulsa e diventa sempre
-- piu' rosso (barra "PRESSIONE"), con la puntina gialla che compare. Davanti a te si accendono i cerchi del
-- cono. Poi "SPLOTCH!": uno spruzzo giallo a cono incolla al pavimento chi e' davanti (pozzette gialle sotto
-- i piedi). Alla fine sulla fronte resta un cerotto a croce: "CEROTTO!" e ti curi un pochino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 185, 160)
	local RED = Color3.fromRGB(220, 50, 50)
	local PUS = Color3.fromRGB(245, 225, 90)
	local BAND = Color3.fromRGB(230, 195, 150)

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
			local red = item.colors[1] or RED
			local yc = G.fxColor(item.fx, PUS)
			local range = 17 * math.clamp(item.size or 1, 0.8, 1.4)
			local zit = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = SKIN, life = 4.5 })
			local tip = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = yc, transp = 1, life = 4.5 })
			local band1 = S.part({ size = Vector3.new(1.1, 0.3, 0.08), color = BAND, transp = 1, life = 4.5 })
			local band2 = S.part({ size = Vector3.new(1.1, 0.3, 0.08), color = BAND, transp = 1, life = 4.5 })
			local st = { grow = 0, popped = false }
			S.say(u.model, "OH NO...", red, 1)
			S.show("meter", u, { tx = "PRESSIONE", c = red, c2 = yc, dur = 1.9 })
			S.anim(1.9, function(a)
				st.grow = a
			end)
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive and u.root and zit.Parent) then
					return false
				end
				local fore = u.root.CFrame * CFrame.new(0, 2.1, -0.75)
				if not st.popped then
					local s = 0.3 + st.grow * 1.1 + math.sin(t * (8 + st.grow * 14)) * 0.08 * st.grow
					zit.Size = Vector3.new(s, s, s)
					zit.Color = SKIN:Lerp(red, st.grow)
					zit.CFrame = fore * CFrame.new(0, 0, -s * 0.3)
					tip.Transparency = st.grow > 0.6 and 0 or 1
					tip.CFrame = fore * CFrame.new(0, s * 0.15, -s * 0.75)
				else
					band1.CFrame = fore * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, 0, 0.7)
					band2.CFrame = fore * CFrame.new(0, 0, -0.12) * CFrame.Angles(0, 0, -0.7)
				end
				return true
			end, 4.5)
			local aimDir = dir or S.dir(u)
			local from
			S.seq({
				{ 0.25, function()
					local e = S.enemy(u, range + 6)
					if e then
						aimDir = G.flatDir(G.pos(u), G.pos(e))
					end
				end },
				{ 1.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					from = G.pos(u)
					aimDir = S.dir(u, { pos = from + aimDir * 10 })
					for i = 1, 3 do
						S.warn(S.ground(from + aimDir * (range * i / 3.4)), 1.5 + i * 1.3, 0.8, yc)
					end
					S.say(u.model, "STA PER SCOPPIARE!", red, 0.8)
				end },
				{ 2.0, function()
					if not (S.alive(rec) and u.alive and from) then
						return
					end
					st.popped = true
					S.remove(zit)
					S.remove(tip)
					S.show("label", G.pos(u) + aimDir * 4 + UP * 3, { tx = "SPLOTCH!", c = yc, size = 1.3 })
					S.fx("cone", { c = yc, dir = aimDir, from = from, range = range })
					S.show("props", G.pos(u) + UP * 1.5, { mode = "ball", c = yc, n = 10, size = 0.5 })
					local list = S.targets(u.team, from, range)
					local cosA = math.cos(math.rad(28))
					for i = 1, #list do
						local e = list[i].u
						if G.flatDir(from, G.pos(e)):Dot(aimDir) >= cosA then
							S.hitOne(u, e, 8 * k, { knock = 12, fx = item.fx, bag = rec })
							S.status(e, "glue", 2.2, 1, u)
							S.say(e.model or G.pos(e), "INCOLLATO!", yc, 1.2)
							local p = S.ground(G.pos(e))
							local pud = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3.4, 3.4), color = yc, mat = "Glass", transp = 0.15,
								cf = CFrame.new(p + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), life = 2.6 })
							S.fade(pud, 2.4)
						end
					end
				end },
				{ 2.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					band1.Transparency = 0
					band2.Transparency = 0
					S.say(u.model, "CEROTTO!", BAND, 1)
					G.heal(u, 5, u)
				end },
			})
		end,
	}
end
