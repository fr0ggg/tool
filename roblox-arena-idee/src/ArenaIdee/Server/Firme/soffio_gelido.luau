-- SOFFIO GELIDO (stella T, strike): il soffio di vento polare che congela chi hai davanti resta. In piu'
-- accanto a te spunta una nuvoletta di neve che batte i denti e prova a dire "BRRR!"... ma fa cosi' freddo
-- che le parole le si congelano in bocca: quattro grosse lettere di ghiaccio, B-R-R-R, cadono per terra e
-- scivolano una dietro l'altra sulla striscia gelata fino al nemico (l'avviso), "TLINK!". Quando lo
-- raggiungono si sciolgono di colpo e la frase si sente solo adesso, fortissima: "...BRRRRR!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local SNOW = Color3.fromRGB(240, 248, 255)
	local DARK = Color3.fromRGB(40, 60, 90)

	-- una lettera fatta di pezzi: asta + pancia + gamba (R) oppure due pance (B)
	local function letter(isB, col, L)
		local ps = {}
		ps[1] = { S.part({ size = Vector3.new(0.6, 3, 0.6), color = col, mat = "Ice", life = L }), CFrame.new(0.7, 0, 0) }
		ps[2] = { S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.6, 1.6), color = col, mat = "Ice", life = L }), CFrame.new(0, 0.75, 0) * CFrame.Angles(0, math.pi / 2, 0) }
		if isB then
			ps[3] = { S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.7, 1.7), color = col, mat = "Ice", life = L }), CFrame.new(0, -0.75, 0) * CFrame.Angles(0, math.pi / 2, 0) }
		else
			ps[3] = { S.part({ size = Vector3.new(0.5, 1.7, 0.5), color = col, mat = "Ice", life = L }), CFrame.new(-0.1, -0.75, 0) * CFrame.Angles(0, 0, 0.5) }
		end
		return ps
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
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
				local cI = item.colors[1] or ICE
				local c = G.fxColor(item.fx, cI)
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(G.pos(u) + d * 3)
				local len = math.max(2, (P - A).Magnitude)
				local L = 3.3
				local cloud = {}
				for i = 1, 3 do
					cloud[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2, 2), color = SNOW, life = L })
				end
				local eyes = {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = DARK, life = L })
				end
				local strip = S.part({ size = Vector3.new(3, 0.1, len + 2), color = cI, mat = "Ice", transp = 1, life = L, cf = CFrame.lookAt((A + P) / 2 + UP * 0.07, (A + P) / 2 + UP * 0.07 + d) })
				local letters = {}
				for i = 1, 4 do
					letters[i] = { parts = letter(i == 1, (i % 2 == 0) and cI or SNOW, L), pos = A + side * 3 + UP * 6, rot = 0 }
				end
				local C = A + side * 3 + UP * 6
				S.loop(function(dt, t)
					if not cloud[1].Parent then
						return false
					end
					local chat = math.sin(t * 50) * 0.12
					local F = S.face(C + Vector3.new(chat, 0, 0), d)
					for i = 1, 3 do
						cloud[i].CFrame = F * CFrame.new((i - 2) * 1.6, (i == 2) and 0.5 or 0, 0)
					end
					for i = 1, 2 do
						eyes[i].CFrame = F * CFrame.new((i == 1) and 0.5 or -0.5, 0.5, -1)
					end
					-- le lettere guardano verso di te, cosi' si leggono
					for i = 1, 4 do
						local lt = letters[i]
						local base = CFrame.lookAt(lt.pos + UP * 1.6, lt.pos + UP * 1.6 - d) * CFrame.Angles(0, 0, lt.rot)
						for j = 1, #lt.parts do
							lt.parts[j][1].CFrame = base * lt.parts[j][2]
						end
					end
					return true
				end, L)
				for i = 1, 4 do
					for j = 1, 3 do
						letters[i].parts[j][1].Transparency = 1
					end
				end
				S.say(cloud[2], "B... B... BRR...", cI, 0.6)
				S.seq({
					{ 0.3, function()
						strip.Transparency = 0.35
						S.warn(P, 4, 1.2, c)
					end },
					{ 0.55, function()
						for i = 1, 4 do
							G.after(0.18 * (i - 1), function()
								local lt = letters[i]
								for j = 1, 3 do
									lt.parts[j][1].Transparency = 0.15
								end
								local p0 = C - UP * 1.5
								-- cade per terra e poi scivola sul ghiaccio fino al nemico
								S.anim(0.25, function(a)
									lt.pos = p0:Lerp(A + side * (1.5 - i * 0.6), a * a)
								end, function()
									S.show("label", lt.pos + UP * 4, { tx = "TLINK!", c = cI, size = 0.6 })
									local p1 = lt.pos
									local p2 = P - d * (2.2 - i * 0.9) + side * ((i - 2.5) * 0.5)
									local seen, last = {}, p1
									S.anim(0.55, function(a)
										lt.pos = p1:Lerp(p2, S.ease.out(a))
										lt.rot = math.sin(a * 12) * 0.15
										S.sweep(u, last, lt.pos, 1.8, 2 * k, { knock = 4, fx = item.fx, bag = rec }, seen)
										last = lt.pos
									end)
								end)
							end, "soffio_gelido")
						end
					end },
					{ 1.8, function()
						S.warn(P, 4.5, 0.6, c)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "...BRRRRR!", c = c, size = 1.5 })
						S.fx("poof", { c = SNOW, pos = P + UP * 1.5, r = 4 })
						local n, list = S.hit(u, P, 4.5, 8 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "freeze", 1.2)
						end
						for i = 1, 4 do
							for j = 1, 3 do
								S.fade(letters[i].parts[j][1], 0.3)
							end
						end
						S.fade(strip, 0.5)
					end },
					{ 2.7, function()
						for i = 1, 3 do
							S.fade(cloud[i], 0.4)
						end
						S.fade(eyes[1], 0.4)
						S.fade(eyes[2], 0.4)
					end },
				})
			end, "soffio_gelido")
		end,
	}
end
