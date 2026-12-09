-- SPILLA (stella L, throw): lanci lo spillone come sempre. In piu' dal cielo piomba una SPILLA DA BALIA
-- gigante che pianta la molla per terra proprio sotto il nemico, tutta aperta (cerchio d'avviso):
-- "APERTA...". Poi l'ago si richiude su di lui e il fermaglio scatta, "CLIC!": resta appuntato li' come
-- un fiocco sul vestito. Dopo un attimo la molla si stanca, "SPLING!", e l'ago lo scatta via in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(205, 210, 220)
	local L = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cM = item.colors[1] or STEEL
			local cH = item.colors[2] or Color3.fromRGB(220, 50, 60)
			local c = G.fxColor(item.fx, cH)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local T = 3.6
				local coil = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2.4, 2.4), color = cM, mat = "Metal", life = T })
				local bar = S.part({ size = Vector3.new(0.45, L, 0.45), color = cM, mat = "Metal", life = T })
				local needle = S.part({ size = Vector3.new(0.35, L, 0.35), color = cM, mat = "Metal", life = T })
				local clasp = S.part({ size = Vector3.new(1.3, 1.8, 1.3), color = cH, mat = "Metal", life = T })
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cM, mat = "Metal", life = T })
				local st = { y = 22, ang = 1.25, wob = 0 }
				local F = CFrame.lookAt(P, P + d)
				S.loop(function(dt, t)
					if not (coil.Parent and S.alive(rec)) then
						return false
					end
					local base = F * CFrame.new(0, st.y, 0) * CFrame.Angles(0, 0, math.sin(t * 40) * 0.05 * st.wob)
					coil.CFrame = base * CFrame.new(0, 1.2, 0)
					local bcf = base * CFrame.Angles(-0.28, 0, 0)
					bar.CFrame = bcf * CFrame.new(0, L / 2, 0)
					clasp.CFrame = bcf * CFrame.new(0, L - 0.4, 0)
					local ncf = base * CFrame.Angles(st.ang, 0, 0)
					needle.CFrame = ncf * CFrame.new(0, L / 2, 0)
					tip.CFrame = ncf * CFrame.new(0, L, 0)
					return true
				end, T)
				S.warn(P, 4, 1.4, c)
				S.say(P + UP * 11, "APERTA...", c, 0.9)
				S.anim(0.45, function(a)
					st.y = 22 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P, r = 3 })
					S.shake(P, 0.6)
				end)
				S.seq({
					{ 1.1, function()
						S.anim(0.3, function(a)
							st.ang = 1.25 - (1.25 - 0.28) * S.ease.back(a)
						end)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 10, { tx = "CLIC!", c = cH, size = 1.2 })
						S.show("sparkle", clasp.Position, { c = cM, n = 6 })
						local _, list = S.hit(u, P, 3.8, 8 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.3)
						end
						st.wob = 1
						S.warn(P, 4, 1.1, c)
					end },
					{ 2.0, function()
						S.say(coil, "NNNH...", cM, 0.6)
					end },
					{ 2.5, function()
						st.wob = 0
						S.anim(0.12, function(a)
							st.ang = 0.28 + 1.5 * a
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "SPLING!", c = cM, size = 1.3 })
						S.hit(u, P, 4.2, 6 * k, { knock = 12, up = 14, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						for _, p in ipairs({ coil, bar, needle, clasp, tip }) do
							if p.Parent then
								S.fade(p, 0.4)
							end
						end
					end },
				})
			end, "spilla")
		end,
	}
end
