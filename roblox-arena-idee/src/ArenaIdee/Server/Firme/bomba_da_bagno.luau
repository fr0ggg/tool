-- BOMBA DA BAGNO (stella G, bomba): la bombetta rimbalza accanto al nemico e comincia a frizzare
-- girando come un irrigatore: escono tre getti di schiuma colorata (rosa, viola, azzurro), prima pallidi
-- (l'avviso, col cerchio a terra), poi pieni. "FRIZZZ!": i getti fanno un giro completo e chi viene
-- spazzato gira confuso. Alla fine la bombetta si scioglie in un arcobaleno profumato: "PLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 200)
	local VIOLET = Color3.fromRGB(170, 110, 230)
	local SKY = Color3.fromRGB(120, 200, 255)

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
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local L = 9 * sz
			local cols = { item.colors[1] or PINK, item.colors[2] or VIOLET, item.colors[3] or SKY }
			local fxc = G.fxColor(item.fx, cols[2])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local tp = e and G.pos(e) or S.aim(u, rec.ps.aim, 30)
				local fd = G.flatDir(G.pos(u), tp)
				if fd.Magnitude < 0.01 then
					fd = S.dir(u, rec.ps.aim)
				end
				-- atterra un po' prima del nemico: lui e' dentro il giro dei getti
				local C = S.ground(tp - fd * 3)
				local ball = S.model(item, { height = 1.6 * sz })
				S.remove(ball, 3.2)
				S.fly(ball, G.pos(u) + UP * 2, C + UP * 0.8, 0.45, 6, nil, 2)
				S.say(u.model, "AL BAGNO!", cols[1], 0.6)
				local jets = {}
				local ang0 = math.atan2(fd.Z, fd.X)
				local function placeJets(ang)
					local base = C + UP * 1
					for i = 1, 3 do
						local a = ang + (i - 1) * math.pi * 2 / 3
						local tip = base + Vector3.new(math.cos(a), 0, math.sin(a)) * L
						if jets[i] and jets[i].Parent then
							jets[i].CFrame = CFrame.lookAt((base + tip) / 2, tip)
						end
					end
				end
				S.seq({
					{ 0.5, function()
						if not S.alive(rec) then
							return
						end
						S.say(C + UP * 4, "FRIZZ...", fxc, 0.7)
						S.show("sparkle", C + UP, { c = cols[1], c2 = cols[3], n = 10 })
						S.warn(C, L, 0.7, fxc)
						for i = 1, 3 do
							jets[i] = S.part({ size = Vector3.new(1.4, 1.4, L), color = cols[i], neon = true, transp = 0.8, life = 2.2 })
						end
						placeJets(ang0)
						S.spin(ball, 2, 0.7)
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", C + UP * 6, { tx = "FRIZZZ!", c = cols[1], size = 1.2 })
						for i = 1, 3 do
							if jets[i].Parent then
								jets[i].Transparency = 0.15
							end
						end
						S.spin(ball, 3, 0.9)
						local seen = {}
						S.anim(0.9, function(a)
							local ang = ang0 + a * math.pi * 2
							placeJets(ang)
							for i = 1, 3 do
								local aa = ang + (i - 1) * math.pi * 2 / 3
								local tip = C + UP * 1 + Vector3.new(math.cos(aa), 0, math.sin(aa)) * L
								local hits = S.sweep(u, C + UP * 1, tip, 1.6, 10 * k, { knock = 22, fx = item.fx, bag = rec }, seen)
								for j = 1, #hits do
									S.status(hits[j], "confuse", 1.5, 1, u)
									S.say(hits[j].model, "CHE PROFUMO?!", cols[i], 0.7)
								end
							end
						end, function()
							for i = 1, 3 do
								S.fade(jets[i], 0.3)
							end
						end)
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.remove(ball)
						S.show("rainbow", C + UP * 2, { c = cols[1], r = 6 })
						S.fx("cloud", { c = cols[2], pos = C + UP * 2, r = 5, time = 1.2 })
						S.show("label", C + UP * 5, { tx = "PLOP!", c = cols[3] })
						S.hit(u, C, 4.5, 3 * k, { knock = 15, fx = item.fx, bag = rec })
					end },
				})
			end, "bomba da bagno")
		end,
	}
end
