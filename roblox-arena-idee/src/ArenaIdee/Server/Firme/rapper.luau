-- RAPPER (stella G, arma): le rime a raffica restano. Al primo colpo e poi ogni 15 parte il FLOW, ma quello
-- vero: "SENTI IL FLOW!", per terra si accende una corsia dorata fino al nemico e dal microfono esce un
-- FIUME di parole d'oro ("YO!", "BEAT!", "RIMA!") che scorre sul pavimento e se lo porta via come la
-- corrente. Poi "RIAVVOLGI!": le parole si fermano, lampeggiano (l'avviso) e il fiume scorre all'indietro
-- trascinandolo di nuovo. Alla fine "STOP!": le parole saltano in aria e svaniscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local INK = Color3.fromRGB(25, 25, 30)
	local WORDS = { "YO!", "BEAT!", "RIMA!", "FLOW!" }
	local N = 8

	local function flow(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local e = S.enemy(u, 40)
		if not e then
			return false
		end
		local k = S.mul(item)
		local cA = G.fxColor(item.fx, item.colors[1] or GOLD)
		local cB = item.colors[2] or INK
		local U = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = U + d * 2 + UP * 0.9
		local Z = P + d * 5 + UP * 0.9
		local len = (Z - A).Magnitude
		local L = 3.2
		local lane = S.part({ size = Vector3.new(3.4, 0.1, len), cf = CFrame.lookAt((A + Z) / 2 - UP * 0.82, Z - UP * 0.82), color = cA, neon = true, transp = 0.6, life = L })
		local blocks, last = {}, {}
		for i = 1, N do
			blocks[i] = S.part({ size = Vector3.new(1.6, 1.1, 1.1), color = (i % 2 == 0) and cA or cB, neon = (i % 2 == 0), transp = 1, life = L })
			last[i] = A
		end
		S.say(u.model, "SENTI IL FLOW!", cA, 0.8)
		S.warn(P, 3.2, 0.75, cA)
		local function river(from, to, dmg, opts, dur)
			local seen = {}
			for i = 1, N do
				last[i] = from
			end
			S.anim(dur, function(a)
				for i = 1, N do
					local s = math.clamp(a * 1.6 - (i - 1) * 0.085, 0, 1)
					local b = blocks[i]
					if b.Parent then
						local p = from:Lerp(to, s) + UP * math.abs(math.sin(s * 9 + i)) * 0.6
						b.Transparency = (s > 0 and s < 1) and 0 or 1
						b.CFrame = CFrame.lookAt(p, p + (to - from).Unit) * CFrame.Angles(0, 0, math.sin(s * 12 + i) * 0.3)
						if s > 0 and s < 1 and u.alive then
							S.sweep(u, last[i], p, 2.2, dmg, opts, seen)
						end
						last[i] = p
					end
				end
			end)
		end
		S.seq({
			{ 0.8, function()
				river(A, Z, 6 * k, { knock = 8, fx = item.fx, bag = w }, 0.9)
				for j = 1, #WORDS - 1 do
					G.after(0.15 + j * 0.15, function()
						S.show("label", A:Lerp(Z, j / #WORDS) + UP * 3, { tx = WORDS[j], c = (j % 2 == 0) and cA or Color3.new(1, 1, 1), size = 0.8 })
					end, "rapper parola")
				end
			end },
			{ 1.75, function()
				S.show("label", P + UP * 6, { tx = "RIAVVOLGI!", c = cA, size = 1.2 })
				S.warn(P + d * 2, 3.6, 0.6, cA)
				for i = 1, N do
					local b = blocks[i]
					b.Transparency = 0
					b.CFrame = CFrame.new(Z:Lerp(A, (i - 1) / (N * 3)))
					S.anim(0.5, function(a)
						if b.Parent then
							b.Color = (math.floor(a * 8) % 2 == 0) and cA or cB
						end
					end)
				end
			end },
			{ 2.35, function()
				river(Z, A, 7 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = w }, 0.7)
			end },
			{ 2.75, function()
				S.show("label", A + UP * 4, { tx = "STOP!", c = cA, size = 1.1 })
				for i = 1, N do
					local b = blocks[i]
					if b.Parent then
						b.Transparency = 0
						S.fly(b, b.Position, b.Position + UP * 4 + d * (i - N / 2) * 0.3, 0.25, 2)
						S.fade(b, 0.25)
					end
				end
				S.fade(lane, 0.25)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 15 ~= 1 then
				return false
			end
			return flow(ps, item, w)
		end,
	}
end
