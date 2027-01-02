-- CARTELLO DI BENVENUTO (stella S, build): il cartello che saluta e incanta chi passa resta. In piu'
-- accanto al nemico spunta un secondo cartello col CONTAVISITATORI: "997... 998... 999..." e un faro lo
-- segue (il cerchio e' l'avviso). "1000! SEI IL MILLESIMO VISITATORE!": una COCCARDA d'oro gigante vola e
-- gli si stampa sul petto, "PREMIATO!", e lui resta incantato. Poi il cartello si inchina verso di lui e
-- spara una salva di coriandoli di festa che lo lancia in aria: "BENVENUTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 90, 200)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local DIGIT = Color3.fromRGB(255, 120, 60)
	local GREY = Color3.fromRGB(150, 155, 165)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BLUE
				local cW = item.colors[2] or WHITE
				local c = G.fxColor(item.fx, GOLD)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P + side * 5 - d * 1.5
				local L = 3.5
				local post1 = S.part({ size = Vector3.new(0.35, 6, 0.35), color = GREY, mat = "Metal", life = L })
				local post2 = S.part({ size = Vector3.new(0.35, 6, 0.35), color = GREY, mat = "Metal", life = L })
				local panel = S.part({ size = Vector3.new(4.6, 2.2, 0.25), color = cB, life = L })
				local edge = S.part({ size = Vector3.new(4.9, 2.5, 0.2), color = cW, life = L })
				local counter = S.part({ size = Vector3.new(3, 1, 0.3), color = Color3.fromRGB(20, 20, 25), life = L })
				-- la coccarda: disco d'oro, bottone e due code
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.4, 2.4), color = GOLD, mat = "Fabric", life = L })
				local button = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.2, 1.2), color = cB, life = L })
				local tail1 = S.part({ size = Vector3.new(0.6, 1.8, 0.15), color = cB, life = L })
				local tail2 = S.part({ size = Vector3.new(0.6, 1.8, 0.15), color = cB, life = L })
				local toP = G.flatDir(Q, P)
				local st = { y = -7, bow = 0, ros = Q + UP * 6, rspin = 0 }
				S.loop(function(dt, t)
					if not panel.Parent then
						return false
					end
					local base = CFrame.lookAt(Q + UP * st.y, Q + UP * st.y + toP) * CFrame.Angles(-st.bow, 0, 0)
					post1.CFrame = base * CFrame.new(-1.8, 3, 0)
					post2.CFrame = base * CFrame.new(1.8, 3, 0)
					edge.CFrame = base * CFrame.new(0, 5.4, 0.05)
					panel.CFrame = base * CFrame.new(0, 5.4, -0.05)
					counter.CFrame = base * CFrame.new(0, 3.6, -0.1)
					local rc = CFrame.lookAt(st.ros, st.ros - d) * CFrame.Angles(0, 0, st.rspin)
					disc.CFrame = rc * CFrame.Angles(0, math.pi / 2, 0)
					button.CFrame = rc * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, math.pi / 2, 0)
					tail1.CFrame = rc * CFrame.new(-0.4, -1.5, 0.05) * CFrame.Angles(0, 0, 0.25)
					tail2.CFrame = rc * CFrame.new(0.4, -1.5, 0.05) * CFrame.Angles(0, 0, -0.25)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = -7 * (1 - S.ease.back(a))
				end, function()
					S.say(panel, "BENVENUTI!", cW, 0.5)
				end)
				local nums = { "997...", "998...", "999..." }
				for i = 1, 3 do
					G.after(0.35 + i * 0.32, function()
						S.say(counter, nums[i], DIGIT, 0.3)
					end, "contavisitatori")
				end
				S.show("spot", P, { c = GOLD, dur = 1.4 })
				S.warn(P, 3, 1, c)
				S.seq({
					{ 1.45, function()
						S.show("label", P + UP * 8, { tx = "1000! SEI IL MILLESIMO VISITATORE!", c = GOLD, size = 1.1 })
						local from = st.ros
						local to = P + UP * 3.6 - d * 0.9
						S.anim(0.35, function(a)
							st.ros = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 3
							st.rspin = a * 4 * math.pi
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "PREMIATO!", c = cB, size = 1.2 })
							local _, list = S.hit(u, P, 3, 5 * k, { knock = 6, fx = item.fx, bag = rec })
							for i = 1, #(list or {}) do
								S.status(list[i].u, "charm", 1.3)
							end
						end)
					end },
					{ 1.9, function()
						S.warn(P, 4, 0.65, c)
						S.anim(0.4, function(a)
							st.bow = 0.5 * S.ease.out(a)
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(panel, "BENVENUTO!", cW, 0.8)
						S.show("confetti", P + UP * 4, { c = GOLD, c2 = cB, n = 16 })
						S.show("firework", P + side * 2, { c = GOLD, n = 3 })
						S.shake(P, 0.35)
						S.hit(u, P, 4, 8 * k, { knock = 10, up = 22, fx = item.fx, bag = rec })
						S.anim(0.3, function(a)
							st.bow = 0.5 * (1 - a)
						end)
						for _, p in ipairs({ disc, button, tail1, tail2 }) do
							S.fade(p, 0.3)
						end
					end },
					{ 3.1, function()
						for _, p in ipairs({ post1, post2, panel, edge, counter }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "cartello benvenuto")
		end,
	}
end
