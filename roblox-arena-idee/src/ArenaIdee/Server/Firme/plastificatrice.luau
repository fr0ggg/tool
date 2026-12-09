-- PLASTIFICATRICE (stella K, trap): chi la calpesta resta plastificato e immobile come sempre. In piu' la
-- macchina si scalda ("SCALDA... BIP!") e fa uscire i suoi due RULLI CALDI arancioni, che rotolano per
-- terra fino al nemico e oltre (la scia di cerchi avvisa): "SFRRRR!". Chi ci passa sotto esce lucido e
-- rigido dentro un foglio di plastica che luccica, "PLASTIFICATO!", finche' la plastica non si crepa: "CRIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOT = Color3.fromRGB(255, 140, 50)
	local GLOSS = Color3.fromRGB(210, 235, 255)
	local GREY = Color3.fromRGB(120, 125, 135)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREY
			local c = G.fxColor(item.fx, HOT)
			S.say(S.ground(spot) + UP * 3, "SCALDA... BIP!", c, 0.8)
			S.show("meter", S.ground(spot) + UP * 2, { tx = "CALDO", c = c, dur = 0.7 })
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local A = S.ground(spot)
				local P = S.ground(e and G.pos(e) or (A + dir * 12))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local B = P + d * 3
				local D = (Vector3.new(B.X, A.Y, B.Z) - A).Magnitude
				for i = 1, 4 do
					S.warn(A + d * (D * i / 4), 2.4, 0.55 + 0.12 * i, c)
				end
				S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 0.4 })
				local low = S.part({ shape = "Cylinder", size = Vector3.new(4.6, 1.5, 1.5), color = c, mat = "Neon", life = 2.2 })
				local high = S.part({ shape = "Cylinder", size = Vector3.new(4.6, 1.5, 1.5), color = cG, mat = "Metal", life = 2.2 })
				local sheet = S.part({ size = Vector3.new(4.2, 0.1, 0.4), color = GLOSS, mat = "Glass", transp = 0.4, life = 2.2 })
				local seen = {}
				local shells = {}
				local prev = A
				local spin = 0
				local function place(p)
					spin = spin + 0.35
					local f = S.face(p, d)
					low.CFrame = f * CFrame.new(0, 0.75, 0) * CFrame.Angles(spin, 0, 0)
					high.CFrame = f * CFrame.new(0, 2.25, 0) * CFrame.Angles(-spin, 0, 0)
					local len = math.max(0.4, (Vector3.new(p.X, A.Y, p.Z) - A).Magnitude)
					sheet.Size = Vector3.new(4.2, 0.1, len)
					sheet.CFrame = S.face(A + d * (len / 2) + UP * 0.1, d)
				end
				place(A)
				S.seq({
					{ 0.7, function()
						S.say(low, "SFRRRR!", c, 0.6)
						S.anim(0.6, function(a)
							if not (S.alive(rec) and u.alive) then
								return
							end
							local p = A + d * (D * a)
							place(p)
							local hits = S.sweep(u, prev, p, 2.3, 6 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec }, seen)
							prev = p
							for i = 1, #hits do
								local tp = S.ground(G.pos(hits[i]))
								local shell = S.part({ size = Vector3.new(3.4, 5.6, 3.4), color = GLOSS, mat = "Glass", transp = 0.55, life = 1.7, cf = CFrame.new(tp + UP * 2.8) })
								shells[#shells + 1] = shell
								S.show("label", tp + UP * 7, { tx = "PLASTIFICATO!", c = GLOSS, size = 1 })
								S.show("sparkle", tp + UP * 3, { c = GLOSS, n = 8 })
								S.warn(tp, 3, 1, GLOSS)
								G.after(1, function()
									if shell.Parent then
										S.fade(shell, 0.15)
									end
									if not (S.alive(rec) and u.alive) then
										return
									end
									S.show("label", tp + UP * 6, { tx = "CRIC!", c = c, size = 1.2 })
									S.show("props", tp + UP * 2.5, { c = GLOSS, c2 = c, n = 10, mode = "wedge" })
									S.hit(u, tp, 3, 5 * k, { knock = 14, up = 8, fx = item.fx, bag = rec })
								end, "plastificatrice crepa")
							end
						end, function()
							S.fade(low, 0.3)
							S.fade(high, 0.3)
							S.fade(sheet, 0.5)
						end)
					end },
					{ 2.6, function()
						for i = 1, #shells do
							if shells[i].Parent then
								S.fade(shells[i], 0.2)
							end
						end
					end },
				})
			end, "plastificatrice")
		end,
	}
end
