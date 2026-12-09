-- UNCINO (stella G, lancio): fai roteare l'uncino arrugginito sopra la testa ("ZING ZING!") e lo lanci
-- sul nemico (cerchio d'avviso): "AGGANCIATO!". Poi l'uncino gli corre attorno e lo avvolge con la fune,
-- giro dopo giro, come lo spago di una TROTTOLA ("GIRA... GIRA...", secondo cerchio). Tu dai uno strattone,
-- "TIRA!": la fune si srotola di colpo e il nemico gira su se stesso come una trottola, tutto confuso,
-- volando verso di te tra scaglie di ruggine.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(150, 80, 40)
	local ROPE = Color3.fromRGB(170, 140, 90)
	local NS = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RUST)
			local hook = S.model(item, { height = 1.6 })
			S.remove(hook, 3.4)
			local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, mat = "Fabric", life = 3.4 })
			local coils = {}
			local hpos = G.pos(u) + UP * 4
			local P, e, mode = nil, nil, "whirl"
			S.say(u.model, "ZING ZING!", c, 0.7)
			S.loop(function(dt, t)
				if not (hook.Parent and u.alive) then
					S.remove(rope)
					return false
				end
				local hand = G.pos(u) + UP * 1.5
				if mode == "whirl" then
					local ang = t * 14
					hpos = G.pos(u) + UP * 4 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.5
				elseif mode == "wrap" and P then
					local ang = t * 16
					hpos = P + UP * (1.5 + (t % 0.6) * 3) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.8
				end
				S.place(hook, CFrame.lookAt(hpos, hpos + G.flatDir(hand, hpos) + Vector3.new(0, 0.01, 0)))
				local mid = (hand + hpos) / 2
				rope.Size = Vector3.new(0.15, 0.15, math.max(0.2, (hpos - hand).Magnitude))
				rope.CFrame = CFrame.lookAt(mid, hpos)
				return true
			end, 3.4)
			S.seq({
				{ 0.2, function()
					local t = S.enemy(u, 45)
					P = S.ground(t and G.pos(t) or (spot or S.front(u, 14)))
					S.warn(P, 3.5, 0.7, c)
				end },
				{ 0.6, function()
					if not (P and u.alive) then
						return
					end
					mode = "fly"
					local from = hpos
					S.anim(0.3, function(a)
						hpos = from:Lerp(P + UP * 2, a) + UP * (3 * 4 * a * (1 - a))
					end)
				end },
				{ 0.9, function()
					if not (P and u.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 6, { tx = "AGGANCIATO!", c = c, size = 0.9 })
					local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 3, slow = 1.2, fx = item.fx, bag = rec })
					e = list and list[1] and list[1].u
					if e then
						P = S.ground(G.pos(e))
					end
					mode = "wrap"
					S.say(P + UP * 5, "GIRA... GIRA...", ROPE, 0.8)
					S.warn(P, 4, 0.7, c)
					-- i giri di fune attorno al nemico, uno dopo l'altro
					for i = 1, NS * 2 do
						G.after(0.04 * i, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local ang = (i % NS) * math.pi * 2 / NS
							local h = (i <= NS) and 1.8 or 3.2
							local p = P + UP * h + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.5
							coils[i] = S.part({ size = Vector3.new(1.4, 0.2, 0.2), color = ROPE, mat = "Fabric", cf = CFrame.lookAt(p, P + UP * h) * CFrame.Angles(0, math.pi / 2, 0), life = 1.5 })
						end, "uncino giri")
					end
				end },
				{ 1.6, function()
					if not (P and u.alive and S.alive(rec)) then
						return
					end
					mode = "fly"
					S.say(u.model, "TIRA!", c, 0.6)
					S.show("label", P + UP * 6, { tx = "TROTTOLA!", c = ROPE, size = 1.1 })
					S.show("glyphs", P + UP * 3, { tx = "@", c = c, n = 6, mode = "orbit", dur = 1 })
					S.show("props", P + UP * 2, { c = c, n = 6, mode = "wedge" })
					for i = 1, #coils do
						local q = coils[i]
						if q and q.Parent then
							local out = Vector3.new(q.Position.X - P.X, 0, q.Position.Z - P.Z)
							out = (out.Magnitude > 0.01) and out.Unit or UP
							S.fly(q, q.Position, q.Position + out * 6, 0.4, 2)
							S.fade(q, 0.4)
						end
					end
					local d = G.flatDir(P, G.pos(u))
					local _, list = S.hit(u, P, 4, 9 * k, { knock = 5, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 1.5, 1, u)
						G.knock(list[j].u, d * 40 + UP * 14)
					end
					local from = hpos
					S.anim(0.4, function(a)
						hpos = from:Lerp(G.pos(u) + UP * 2, a)
					end, function()
						S.fade(hook, 0.3)
					end)
				end },
			})
		end,
	}
end
