-- RANA (stella C, salto): una ranocchia ti salta sulla testa ("CRA CRA!") e con lei spicchi un salto
-- altissimo. In cima al salto sotto il nemico piu' vicino si accende il cerchio rosa: la rana srotola
-- la lingua lunghissima, lo appiccica ("SLURP!") e lo tira verso di te. Mentre ricadi, dove atterrerai
-- compare il cerchio verde: atterri su una ninfea che schizza acqua tutt'intorno ("PLOF!"), proprio
-- addosso al nemico appena tirato giu'. Poi la ranocchia salta via e sparisce in un tuffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TONGUE = Color3.fromRGB(255, 120, 160)
	local PAD = Color3.fromRGB(70, 170, 80)
	local WATER = Color3.fromRGB(110, 190, 255)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive and u.root) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PAD)
		local sz = math.clamp(item.size or 1, 0.7, 1.8)

		-- 1) la ranocchia sulla testa
		local frog = S.model(item, { height = 1.3 * sz })
		local function head()
			return G.pos(u) + UP * 3.4
		end
		S.place(frog, S.face(head(), dir))
		S.grow(frog, 0.2, 1, 0.25)
		S.say(frog, "CRA CRA!", c, 1)
		local riding = true
		S.loop(function()
			if not (riding and frog.Parent and u.alive and u.root) then
				return false
			end
			local look = u.root.CFrame.LookVector
			S.place(frog, S.face(head(), Vector3.new(look.X, 0, look.Z)))
			return true
		end, 3)
		-- zampe di dietro che scattano: si parte
		S.pose(frog, "LegBL", CFrame.Angles(math.rad(-60), 0, 0), 0.12)
		S.pose(frog, "LegBR", CFrame.Angles(math.rad(-60), 0, 0), 0.12)
		local h = math.max(18, ((item.p and item.p.dist) or 50) * 0.5)
		G.motion(u, "impulse", Vector3.new(dir.X * 18, math.sqrt(2 * workspace.Gravity * h), dir.Z * 18))
		S.fx("jump", { pos = S.ground(G.pos(u)), c = c })
		S.show("ring", S.ground(G.pos(u)), { c = WATER, r = 4 })

		local e
		local tongue, tip
		S.seq({
			-- 2) il bersaglio: cerchio rosa sotto il nemico
			{ 0.25, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.pose(frog, "LegBL", CFrame.new(), 0.3)
				S.pose(frog, "LegBR", CFrame.new(), 0.3)
				e = S.enemy(u, 36)
				if e then
					S.warn(S.ground(G.pos(e)), 3, 0.65, TONGUE)
					S.show("label", G.pos(e) + UP * 4, { tx = "!", c = TONGUE })
				end
			end },
			-- 3) la lingua: parte, si appiccica e tira
			{ 0.9, function()
				if not (e and e.alive and u.alive and S.alive(rec) and frog.Parent) then
					return
				end
				tongue = S.part({ size = Vector3.new(0.35, 0.35, 1), color = TONGUE, neon = true, life = 1.2 })
				tip = S.part({ size = Vector3.new(0.9, 0.9, 0.9), shape = "Ball", color = TONGUE, life = 1.2 })
				S.say(frog, "SLURP!", TONGUE, 0.8)
				local grabbed = false
				S.anim(0.75, function(a)
					if not (tongue.Parent and frog.Parent) then
						return
					end
					local from = S.cf(frog).Position + UP * 0.3
					local to = e.alive and (G.pos(e) + UP * 0.5) or from
					-- fuori in 0,2 s, poi resta attaccata e si riavvolge
					local reach
					if a < 0.27 then
						reach = a / 0.27
					else
						reach = 1 - (a - 0.27) / 0.73 * 0.85
						if not grabbed then
							grabbed = true
							if e.alive then
								S.hitOne(u, e, 6 * k, { knock = 5, fx = item.fx, bag = rec })
								S.status(e, "glue", 1, 1, u)
								S.show("label", G.pos(e) + UP * 3, { tx = "SLURP!", c = TONGUE })
								G.knock(e, G.flatDir(G.pos(e), G.pos(u)) * 55 + UP * 25)
							end
						end
					end
					local p = from:Lerp(to, reach)
					if (p - from).Magnitude < 0.2 then
						p = from + UP * 0.2
					end
					local len = math.max(0.2, (p - from).Magnitude)
					tongue.Size = Vector3.new(0.35, 0.35, len)
					tongue.CFrame = CFrame.lookAt((from + p) / 2, p + Vector3.new(0, 0.001, 0))
					tip.CFrame = CFrame.new(p)
				end, function()
					S.remove(tongue)
					S.remove(tip)
				end)
			end },
			-- 4) il cerchio verde dove ricadi
			{ 1.15, function()
				if u.alive and S.alive(rec) then
					rec.landAt = S.ground(G.pos(u) + dir * 3)
					S.warn(rec.landAt, 6 * sz, 0.75, PAD)
				end
			end },
			-- 5) PLOF! sulla ninfea
			{ 1.9, function()
				riding = false
				if not (u.alive and S.alive(rec) and rec.landAt) then
					return
				end
				local at = rec.landAt
				local pad = S.part({ size = Vector3.new(0.3, 7 * sz, 7 * sz), shape = "Cylinder", color = PAD, mat = "Grass", life = 2.6, cf = CFrame.new(at + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
				local notch = S.part({ size = Vector3.new(2.4 * sz, 0.35, 2.4 * sz), shape = "Wedge", color = WATER, life = 2.6, cf = CFrame.new(at + UP * 0.18 + dir * 2.4 * sz) * CFrame.Angles(0, math.atan2(-dir.X, -dir.Z), 0) })
				local flower = S.part({ size = Vector3.new(1, 1, 1), shape = "Ball", color = Color3.fromRGB(255, 170, 210), life = 2.6, pos = at + UP * 0.6 - dir * 2 })
				S.fx("geyser", { pos = at, r = 5 * sz, c = WATER })
				S.show("ring", at, { c = WATER, r = 8 * sz })
				S.show("label", at + UP * 4, { tx = "PLOF!", c = WATER })
				S.hit(u, at, 6 * sz, 8 * k, { knock = 45, up = 30, fx = item.fx, slow = 1.2, bag = rec })
				S.fade(pad, 2.4)
				S.fade(notch, 2.4)
				S.fade(flower, 2.4)
				-- la ranocchia salta via e si tuffa
				if frog.Parent then
					local from = S.cf(frog).Position
					local to = S.ground(from - dir * 5)
					S.fly(frog, from, to, 0.5, 4, function()
						S.fx("pop", { pos = to, r = 1.5, c = WATER })
						S.remove(frog)
					end)
				end
			end },
			{ 2.6, function()
				riding = false
				S.remove(frog)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3
			rec.expires = G.now() + 3
			run(rec, dir or S.dir(S.owner(rec)))
		end,
	}
end
