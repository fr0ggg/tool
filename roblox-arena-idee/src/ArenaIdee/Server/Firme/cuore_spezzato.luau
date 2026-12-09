-- CUORE SPEZZATO (stella S, strike): l'onda di tristezza che rallenta resta. In piu' accanto al nemico
-- arriva camminando un CUORE con le gambette, tutto grigio e triste: "SOB...". CRAC! gli si apre una crepa
-- a zig zag e sopra il nemico si forma una nuvoletta che piove (il cerchio e' l'avviso: lo rallenta). Ma
-- ecco un NASTRO ADESIVO a croce gigante che vola e si incolla sulla crepa: "TUTTO AGGIUSTATO!". Il cuore torna rosso e
-- felicissimo, corre ad abbracciare il nemico, "ABBRACCIONE!", e lo lancia in aria tra i cuoricini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 45, 80)
	local GREY = Color3.fromRGB(130, 130, 145)
	local CLOUD = Color3.fromRGB(150, 155, 170)
	local RAIN = Color3.fromRGB(110, 170, 255)
	local TAPE = Color3.fromRGB(245, 205, 165)

	-- ricolora solo i pezzi del colore "triste" (gli occhietti restano come sono)
	local function paint(model, from, col)
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and math.abs(p.Color.R - from.R) + math.abs(p.Color.G - from.G) + math.abs(p.Color.B - from.B) < 0.06 then
				p.Color = col
			end
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cH = item.colors[1] or RED
				local cG = item.colors[2] or GREY
				local c = G.fxColor(item.fx, cG)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local heart = S.prop("symbol", "heart", { cG, cG }, 3.5)
				S.place(heart, S.face(P + side * 8, -side))
				S.remove(heart, L)
				local wk = S.legs(heart, { n = 2, len = 1.6, color = cG })
				S.say(heart, "SOB...", CLOUD, 0.7)
				wk:go(P + side * 3.6, 12)
				local cloud = {}
				for i = 1, 3 do
					cloud[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.8, 2.4), color = CLOUD, transp = 1, life = L })
					cloud[i].CFrame = CFrame.new(P + UP * 8 + side * (i - 2) * 1.5)
				end
				local crack = {}
				S.seq({
					{ 0.7, function()
						if not heart.Parent then
							return
						end
						S.show("label", P + side * 3.6 + UP * 6, { tx = "CRAC!", c = cG, size = 1 })
						local hc = S.cf(heart).Position
						for i = 1, 3 do
							local a = hc + UP * (1.2 - i * 0.8) - side * 1.1
							crack[i] = S.part({ size = Vector3.new(0.25, 0.9, 0.25), color = Color3.fromRGB(40, 40, 50), life = 1.2 })
							crack[i].CFrame = CFrame.lookAt(a, a - side) * CFrame.Angles(0, 0, (i % 2 == 0) and 0.6 or -0.6)
						end
						for i = 1, 3 do
							S.anim(0.3, function(x)
								cloud[i].Transparency = 1 - x * 0.9
							end)
						end
						S.warn(P, 3.5, 0.6, c)
					end },
					{ 1.3, function()
						if not u.alive then
							return
						end
						for i = 1, 6 do
							local drop = S.part({ size = Vector3.new(0.2, 0.6, 0.2), color = RAIN, neon = true, life = 0.4 })
							local off = side * (math.random() * 4 - 2) + d * (math.random() * 3 - 1.5)
							S.fly(drop, P + UP * 7 + off, P + off, 0.35, 0)
						end
						S.say(P + UP * 9, "PLIC PLIC...", RAIN, 0.6)
						S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 1.45, function()
						if not heart.Parent then
							return
						end
						-- il nastro adesivo a croce vola dal cielo e si attacca sulla crepa
						local hc = S.cf(heart).Position - side * 1.15
						for i = 1, 2 do
							local tp = S.part({ size = Vector3.new(0.2, 0.7, 2.4), color = TAPE, life = 2.2 })
							local to = CFrame.lookAt(hc, hc - side) * CFrame.Angles(0, 0, (i == 1) and 0.7 or -0.7)
							S.fly(tp, hc + UP * 12, hc, 0.3, 0, function()
								if tp.Parent then
									tp.CFrame = to * CFrame.Angles(0, math.pi / 2, 0)
								end
							end)
						end
					end },
					{ 1.8, function()
						if not heart.Parent then
							return
						end
						for i = 1, 3 do
							if crack[i] then
								S.remove(crack[i])
							end
							S.fade(cloud[i], 0.3)
						end
						paint(heart, cG, cH)
						S.say(heart, "TUTTO AGGIUSTATO!", cH, 0.8)
						S.show("sparkle", S.cf(heart).Position, { c = cH, n = 8 })
						wk:hop(1.5, 0.4)
						S.warn(P, 3.5, 0.7, cH)
					end },
					{ 2.4, function()
						if not heart.Parent then
							return
						end
						wk:go(P + side * 0.8, 18)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "ABBRACCIONE!", c = cH, size = 1.3 })
						S.show("confetti", P + UP * 4, { c = cH, c2 = Color3.fromRGB(255, 170, 200), n = 10 })
						local _, list = S.hit(u, P, 3.5, 9 * k, { knock = 8, up = 20, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "charm", 1.2)
						end
					end },
					{ 3.3, function()
						if heart.Parent then
							S.fade(heart, 0.3)
						end
					end },
				})
			end, "cuore spezzato")
		end,
	}
end
