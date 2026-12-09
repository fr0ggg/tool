-- TELEGRAMMA (stella S, shoot): i messaggi-lampo che stordiscono restano. Al primo colpo e poi ogni sei,
-- da te al nemico si tende il filo del telegrafo tra due pali, con quattro PASSEROTTI appollaiati sopra di
-- lui. Il messaggio corre lungo il filo, "ZZZIP!", e i passerotti saltano su per lo spavento: "CIP!".
-- In cielo si mettono in fila e formano la parola S-T-O-P. Poi scendono in picchiata uno alla volta sul
-- nemico (il cerchio e' l'avviso), e l'ultima lettera, la P, lo ferma davvero: "STOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 50)
	local WIRE = Color3.fromRGB(40, 40, 45)
	local PAPER = Color3.fromRGB(250, 225, 110)
	local BIRD = Color3.fromRGB(150, 105, 70)
	local BEAK = Color3.fromRGB(255, 170, 40)
	local WORD = { "S", "T", "O", "P" }

	local function send(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PAPER
		local c = G.fxColor(item.fx, cP)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 8
		local A = O + d * 2 + side * 2
		local Z = P + d * 5 + side * 2
		local L = 3.8
		local poles = {}
		for i, q in ipairs({ A, Z }) do
			poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.5, 0.5), color = WOOD, mat = "Wood", cf = CFrame.new(q + UP * (H / 2)) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		end
		local wa, wz = A + UP * (H - 0.4), Z + UP * (H - 0.4)
		local wire = S.part({ size = Vector3.new(0.1, 0.1, (wz - wa).Magnitude), color = WIRE, cf = CFrame.lookAt((wa + wz) / 2, wz), life = L })
		local spark = S.part({ size = Vector3.new(0.5, 0.5, 1.2), color = c, neon = true, transp = 1, life = L })
		local birds = {}
		for i = 1, 4 do
			local f = (P + side * 2 + d * ((i - 2.5) * 1.4) - O).Magnitude / (Z - O).Magnitude
			local perch = wa:Lerp(wz, math.clamp(f, 0.05, 0.95)) + UP * 0.45
			birds[i] = {
				body = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.8, 1.1), color = BIRD, cf = S.face(perch, side), life = L }),
				beak = S.part({ size = Vector3.new(0.25, 0.25, 0.4), color = BEAK, life = L }),
				pos = perch,
			}
		end
		S.loop(function()
			if not birds[1].body.Parent then
				return false
			end
			for i = 1, 4 do
				local b = birds[i]
				if b.body.Parent then
					local f = b.face or side
					b.body.CFrame = S.face(b.pos, f)
					b.beak.CFrame = S.face(b.pos, f) * CFrame.new(0, 0.05, -0.6)
				end
			end
			return u.alive
		end, L)
		S.say(u.model, "TELEGRAMMA URGENTE!", cP, 0.7)
		local function moveBird(b, to, dur, arc, done)
			local from = b.pos
			S.anim(dur, function(a)
				b.pos = from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
			end, done)
		end
		-- il messaggio corre sul filo e i passerotti saltano su
		G.after(0.25, function()
			spark.Transparency = 0
			S.show("label", wa + UP * 2, { tx = "ZZZIP!", c = c, size = 0.7 })
			S.anim(0.5, function(a)
				spark.CFrame = CFrame.lookAt(wa:Lerp(wz, a), wz)
			end, function()
				spark.Transparency = 1
			end)
			for i = 1, 4 do
				G.after(0.2 + i * 0.07, function()
					local b = birds[i]
					S.say(b.body, "CIP!", BEAK, 0.4)
					local sky = P - d * 2 + side * ((i - 2.5) * 2.4) + UP * 11
					b.face = -d
					moveBird(b, sky, 0.45, 2, function()
						S.say(b.body, WORD[i], c, 1.7)
					end)
				end, "telegramma cip")
			end
		end, "telegramma filo")
		-- in picchiata, una lettera alla volta
		local Q = P
		G.after(1.3, function()
			if not u.alive then
				return
			end
			Q = S.ground(e.alive and G.pos(e) or P)
			S.warn(Q, 3.2, 1.5, c)
			S.show("label", Q + UP * 13, { tx = "S T O P", c = c, size = 1.1 })
		end, "telegramma avviso")
		for i = 1, 4 do
			local last = (i == 4)
			G.after(1.6 + (i - 1) * 0.3, function()
				local b = birds[i]
				if not (u.alive and b.body.Parent) then
					return
				end
				moveBird(b, Q + UP * 1.5, 0.3, 0, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * (4 + i * 0.5), { tx = last and "STOP!" or WORD[i] .. "!", c = c, size = last and 1.3 or 0.8 })
					S.hit(u, Q, 3.2, (last and 6 or 2.5) * k, { knock = last and 10 or 3, stun = last and 0.8 or 0.15, fx = item.fx, bag = bag })
					moveBird(b, Q + side * ((i - 2.5) * 4) + UP * 14 - d * 3, 0.6, 0, function()
						S.fade(b.body, 0.2)
						S.fade(b.beak, 0.2)
					end)
				end)
			end, "telegramma picchiata")
		end
		G.after(3.2, function()
			S.fade(poles[1], 0.3)
			S.fade(poles[2], 0.3)
			S.fade(wire, 0.3)
		end, "telegramma fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() - (w.tgT or -10) < 3.8 then
				return
			end
			w.tgT = G.now()
			G.after(0.1, function()
				send(ps, item, w)
			end, "telegramma")
		end,
	}
end
