-- FATTORIA (stella F, evocazione): arrivano le due mucche, e attorno al nemico spunta dal prato uno
-- steccato di legno quadrato che si alza piano (e' l'avviso: si fa ancora in tempo a scappare). Chi resta
-- dentro e' "RECINTATO!" e rallentato. Allora le mucche prendono la rincorsa da due lati diversi e
-- sfondano lo steccato a testa bassa ("MUUU!"): le assi volano in aria e chi e' dentro viene travolto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 110, 60)
	local DARKW = Color3.fromRGB(110, 70, 35)
	local GREEN = Color3.fromRGB(120, 200, 80)

	local function charge(cow, from, to, rec, k, delay)
		G.after(delay, function()
			if not (S.alive(rec) and cow.alive) then
				return
			end
			S.hold(cow, 1.2)
			cow.pos = S.ground(from)
			cow.facing = G.flatDir(from, to)
			S.fx("poof", { pos = from + UP * 2, r = 3, c = GREEN })
			local strip = S.part({ size = Vector3.new(3.5, 0.15, (to - from).Magnitude), cf = S.face((from + to) / 2 + UP * 0.1, cow.facing), color = GREEN, neon = true, transp = 0.5, life = 1.1 })
			S.fade(strip, 1)
			if cow.model then
				S.say(cow.model, "MUUU!", Color3.new(1, 1, 1), 0.9)
			end
			local seen = {}
			G.after(0.55, function()
				if not (S.alive(rec) and cow.alive) then
					return
				end
				local last = from
				S.anim(0.5, function(a)
					if not cow.alive then
						return
					end
					local p = S.ground(from:Lerp(to, a))
					cow.pos = p
					S.sweep(cow, last, p, 3, 7 * k, { knock = 45, up = 20, fx = rec.item.fx, bag = rec }, seen)
					last = p
				end)
			end, "fattoria carica")
		end, "fattoria rincorsa")
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local W = 6 * math.clamp(item.size or 1, 0.9, 1.4)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local c = e and S.ground(G.pos(e)) or S.front(u, 14)
				local fwd = G.flatDir(G.pos(u), c)
				if fwd.Magnitude < 0.01 then
					fwd = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-fwd.Z, 0, fwd.X)
				-- lo steccato: 4 pali agli angoli + 2 assi per lato
				local pieces = {}
				local dirs = { fwd, side, -fwd, -side }
				for i = 1, 4 do
					local d = dirs[i]
					local n = Vector3.new(-d.Z, 0, d.X)
					local corner = c + d * W + n * W
					pieces[#pieces + 1] = { p = S.part({ size = Vector3.new(0.6, 3.2, 0.6), color = DARKW, mat = "Wood", life = 4 }), cf = CFrame.new(corner + UP * 1.6) }
					for j = 1, 2 do
						local plank = S.part({ size = Vector3.new(W * 2, 0.45, 0.25), color = WOOD, mat = "Wood", life = 4 })
						pieces[#pieces + 1] = { p = plank, cf = S.face(c + d * W + UP * (0.9 + j * 0.9), n) * CFrame.Angles(0, math.pi / 2, 0) }
					end
				end
				S.anim(0.8, function(a)
					for i = 1, #pieces do
						local pc = pieces[i]
						if pc.p.Parent then
							pc.p.CFrame = pc.cf - UP * (3.4 * (1 - S.ease.out(a)))
						end
					end
				end)
				S.warn(c, W, 0.9, WOOD)
				S.say(c + UP * 5, "TOC TOC TOC...", WOOD, 0.8)
				G.after(0.9, function()
					if not S.alive(rec) then
						return
					end
					local list = S.targets(u.team, c, W)
					for i = 1, #list do
						S.status(list[i].u, "slow", 2.2, 1, u)
						S.say(G.pos(list[i].u) + UP * 3, "RECINTATO!", WOOD, 1)
					end
					local cows = rec.units or {}
					if cows[1] then
						charge(cows[1], c - fwd * 16, c + fwd * 7, rec, k, 0)
					end
					if cows[2] then
						charge(cows[2], c - side * 16, c + side * 7, rec, k, 0.6)
					end
				end, "fattoria recinto")
				-- le assi saltano via quando arrivano le mucche
				G.after(1.7, function()
					S.show("label", c + UP * 4, { tx = "CRASH!", c = WOOD })
					for i = 1, #pieces do
						local pc = pieces[i]
						if pc.p.Parent then
							local p0 = pc.p.Position
							local out = G.flatDir(c, p0)
							S.fly(pc.p, p0, S.ground(p0 + out * 6) + UP * 0.3, 0.7, 5, function()
								S.fade(pc.p, 0.4)
							end, 2)
						end
					end
				end, "fattoria assi")
			end, "fattoria steccato")
		end,
	}
end
