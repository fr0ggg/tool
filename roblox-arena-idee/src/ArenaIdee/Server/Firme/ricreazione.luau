-- RICREAZIONE (stella F, potere): la merenda e la corsa normali restano ("INTERVALLO!"). In piu' sopra di
-- te suona la campanella a mano, "DLIN DLON! TUTTI IN CLASSE!", e dietro al nemico spunta la PORTA DELLA
-- SCUOLA che si spalanca. Dai tuoi piedi parte di corsa una mandria di ZAINETTI con le gambette, uno dopo
-- l'altro, dritti verso la porta: chi sta in mezzo (il cerchio avvisa) viene travolto zaino dopo zaino.
-- L'ultimo, lo zainone ritardatario, "ASPETTATEMI!", lo butta via di peso e la porta sbatte: "SBAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 95, 55)
	local BRASS = Color3.fromRGB(235, 190, 70)
	local NP = 5

	local function recess(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local cV = item.colors[2] or Color3.fromRGB(80, 170, 70)
		local c = G.fxColor(item.fx, cR)
		local cols = { cR, cV, Color3.fromRGB(70, 130, 230), Color3.fromRGB(250, 200, 50), Color3.fromRGB(200, 90, 200) }
		S.say(u.model, "INTERVALLO!", c, 0.6)
		local e = S.enemy(u, 40)
		local P = S.ground(e and G.pos(e) or S.front(u, 12, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.4
		local Q = P + d * 6
		local sd = Vector3.new(-d.Z, 0, d.X)
		-- la porta della scuola: stipiti, architrave e l'anta che gira sul cardine
		local F = S.face(Q, -d)
		S.part({ size = Vector3.new(0.6, 7, 0.8), color = WOOD, mat = "Wood", life = L, cf = F * CFrame.new(-2.2, 3.5, 0) })
		S.part({ size = Vector3.new(0.6, 7, 0.8), color = WOOD, mat = "Wood", life = L, cf = F * CFrame.new(2.2, 3.5, 0) })
		S.part({ size = Vector3.new(5, 0.8, 0.9), color = cR, mat = "Wood", life = L, cf = F * CFrame.new(0, 7.2, 0) })
		local door = S.part({ size = Vector3.new(3.8, 6.6, 0.3), color = cV, mat = "Wood", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BRASS, mat = "Metal", life = L })
		local bell = S.part({ size = Vector3.new(1.2, 1.4, 1.2), color = BRASS, mat = "Metal", life = 1.6 })
		local st = { door = 0, bell = 0 }
		local packs = {}
		for i = 1, NP do
			local big = (i == NP)
			local s = big and 1.8 or 1
			packs[i] = {
				s = s,
				pos = nil,
				body = S.part({ size = Vector3.new(1.6, 1.8, 1) * s, color = cols[i], mat = "Fabric", life = L }),
				flap = S.part({ size = Vector3.new(1.7, 0.6, 1.1) * s, color = cols[(i % NP) + 1], mat = "Fabric", life = L }),
				legL = S.part({ size = Vector3.new(0.3, 0.9, 0.3) * s, color = Color3.new(1, 1, 1), life = L }),
				legR = S.part({ size = Vector3.new(0.3, 0.9, 0.3) * s, color = Color3.new(1, 1, 1), life = L }),
			}
		end
		local A = S.ground(G.pos(u)) + d * 2
		S.loop(function(dt, t)
			if not door.Parent then
				return false
			end
			local hinge = F * CFrame.new(-1.9, 3.3, 0) * CFrame.Angles(0, st.door * 1.6, 0)
			door.CFrame = hinge * CFrame.new(1.9, 0, 0)
			knob.CFrame = hinge * CFrame.new(3.3, 0, -0.3)
			if bell.Parent then
				bell.CFrame = CFrame.new(S.ground(G.pos(u)) + UP * 7) * CFrame.Angles(0, 0, math.sin(t * 18) * 0.6)
			end
			for i = 1, NP do
				local p = packs[i]
				local pos = p.pos or (A + UP * -3)
				local bob = math.abs(math.sin(t * 20 + i)) * 0.4 * p.s
				local cf = S.face(pos + UP * (1.6 * p.s + bob), d)
				p.body.CFrame = cf
				p.flap.CFrame = cf * CFrame.new(0, 0.7 * p.s, 0.05)
				local sw = math.sin(t * 20 + i) * 0.7
				p.legL.CFrame = cf * CFrame.new(-0.45 * p.s, -1.2 * p.s, 0) * CFrame.Angles(sw, 0, 0)
				p.legR.CFrame = cf * CFrame.new(0.45 * p.s, -1.2 * p.s, 0) * CFrame.Angles(-sw, 0, 0)
			end
			return u.alive
		end, L)
		local function run(i)
			local p = packs[i]
			local big = (i == NP)
			local from = A + sd * (big and 0 or ((i % 2 == 0) and 0.8 or -0.8))
			local to = Q + sd * (from - A):Dot(sd)
			local seen = {}
			local last = from
			p.pos = from
			if big then
				S.say(p.body, "ASPETTATEMI!", cols[i], 0.6)
			end
			S.anim(big and 0.75 or 0.6, function(a)
				p.pos = from:Lerp(to, a)
				if u.alive then
					local opts = big and { knock = 24, up = 9, stun = 0.4 } or { knock = 5, stun = 0.15 }
					opts.fx = item.fx
					opts.bag = bag
					S.sweep(u, last + UP, p.pos + UP, big and 2.8 or 2.2, (big and 7 or 2) * k, opts, seen)
				end
				last = p.pos
			end, function()
				S.fade(p.body, 0.15)
				S.fade(p.flap, 0.15)
				S.fade(p.legL, 0.15)
				S.fade(p.legR, 0.15)
			end)
		end
		S.say(bell, "DLIN DLON!", BRASS, 0.6)
		S.anim(0.3, function(a)
			st.door = S.ease.back(a)
		end)
		S.seq({
			{ 0.3, function()
				S.show("label", Q + UP * 9, { tx = "TUTTI IN CLASSE!", c = cV, size = 1 })
				S.warn(P, 3.5, 2, c)
			end },
			{ 0.85, function()
				for i = 1, NP - 1 do
					G.after((i - 1) * 0.16, function()
						run(i)
					end, "ricreazione zaino")
				end
			end },
			{ 1.75, function()
				run(NP)
			end },
			{ 2.6, function()
				S.anim(0.15, function(a)
					st.door = 1 - a
				end, function()
					S.show("label", Q + UP * 6, { tx = "SBAM!", c = cR, size = 1.3 })
					S.shake(Q, 0.3)
				end)
			end },
			{ 3.0, function()
				S.fade(door, 0.3)
				S.fade(knob, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				recess(ps, item)
			end, "ricreazione")
		end,
	}
end
