-- VETRINO (stella O, throw): i vetrini lanciati storti che tagliano restano. In piu' al nemico tocca la
-- lezione di laboratorio "COME SI FA UNO STRISCIO": sotto di lui si posa un vetrino lungo come una strada,
-- dall'alto cade una grossa goccia di colorante viola, "PLOP!" (cerchio d'avviso), e lui si ritrova tutto
-- appiccicoso. Poi arriva un secondo vetrino inclinato, si appoggia alla goccia che si spalma lungo il
-- bordo... e "STRISCIO!": parte di colpo e lo spinge via in fondo alla pista, lasciando una bella striscia
-- colorata. "PRONTO PER IL MICROSCOPIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DYE = Color3.fromRGB(150, 70, 220)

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
			local cG = item.colors[1] or Color3.fromRGB(200, 235, 245)
			local cC = item.colors[2] or Color3.fromRGB(140, 210, 255)
			local cD = G.fxColor(item.fx, DYE)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.3
				local LEN = 15
				local mid = P + d * (LEN / 2 - 3)
				-- vetrino porta-oggetti: cala piatto sotto il nemico
				local slide = S.part({ size = Vector3.new(4, 0.2, LEN), color = cG, mat = "Glass", transp = 0.45, life = L })
				S.anim(0.25, function(a)
					if slide.Parent then
						slide.CFrame = S.face(mid + UP * (0.1 + 8 * (1 - a)), d)
					end
				end)
				S.say(P + UP * 6, "COME SI FA UNO STRISCIO", cC, 0.8)
				local drop = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cD, neon = true, transp = 0.1, life = L })
				drop.CFrame = CFrame.new(P + UP * 14)
				S.warn(P, 2.8, 0.75, cD)
				S.seq({
					{ 0.55, function()
						S.anim(0.2, function(a)
							if drop.Parent then
								drop.CFrame = CFrame.new(P + UP * (14 - 13 * a * a))
							end
						end)
					end },
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						drop.Size = Vector3.new(3.4, 0.5, 3.4)
						drop.CFrame = CFrame.new(P + UP * 0.35)
						S.show("label", P + UP * 6, { tx = "PLOP!", c = cD, size = 1.1 })
						S.show("props", P + UP, { c = cD, n = 6, mode = "ball" })
						local _, list = S.hit(u, P, 2.8, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "glue", 0.9)
						end
					end },
				})
				-- vetrino spalmatore: inclinato a 30 gradi, il bordo basso a terra
				local spr = S.part({ size = Vector3.new(4, 0.2, 5), color = cC, mat = "Glass", transp = 0.3, life = L })
				spr.Transparency = 1
				local tilt = d * math.cos(math.rad(30)) - UP * math.sin(math.rad(30))
				local function putSpr(edge)
					local cen = edge - tilt * 2.5 + UP * 0.25
					spr.CFrame = CFrame.lookAt(cen, cen + tilt)
				end
				local strip
				S.seq({
					{ 1.0, function()
						if not S.alive(rec) then
							return
						end
						spr.Transparency = 0.3
						S.anim(0.35, function(a)
							putSpr(P - d * (4 - 2.6 * a))
						end, function()
							S.say(P + UP * 5, "SI SPALMA...", cD, 0.6)
							if drop.Parent then
								drop.Size = Vector3.new(4, 0.4, 1.2)
								drop.CFrame = S.face(P - d * 1.2 + UP * 0.35, d)
							end
						end)
					end },
					{ 1.4, function()
						if not S.alive(rec) then
							return
						end
						S.part({ size = Vector3.new(4, 0.1, LEN - 2), color = cD, neon = true, transp = 0.6, life = 0.7, cf = S.face(P + d * (LEN / 2 - 2) + UP * 0.3, d) })
						S.warn(P, 3, 0.65, cD)
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "STRISCIO!", c = cD, size = 1.3 })
						strip = S.part({ size = Vector3.new(3.6, 0.15, 0.2), color = cD, transp = 0.2, life = L })
						if drop.Parent then
							drop:Destroy()
						end
						local seen = {}
						local a0 = P - d * 1.4
						local prev = a0
						S.anim(0.35, function(a)
							local edge = a0 + d * (LEN - 2) * a
							putSpr(edge)
							local len = math.max(0.2, (edge - a0).Magnitude)
							if strip.Parent then
								strip.Size = Vector3.new(3.6, 0.15, len)
								strip.CFrame = S.face((a0 + edge) / 2 + UP * 0.3, d)
							end
							if u.alive then
								S.sweep(u, prev + UP, edge + UP, 2.2, 8 * k, { knock = 40, stun = 0.4, fx = item.fx, bag = rec }, seen)
							end
							prev = edge
						end)
					end },
					{ 2.55, function()
						S.say(P + d * (LEN - 3) + UP * 5, "PRONTO PER IL MICROSCOPIO!", cC, 0.7)
						S.show("sparkle", P + d * (LEN - 3), { c = cC, n = 8 })
						S.fade(spr, 0.4)
						S.fade(slide, 0.6)
						if strip and strip.Parent then
							S.fade(strip, 0.6)
						end
					end },
				})
			end, "vetrino")
		end,
	}
end
