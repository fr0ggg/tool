-- OPS (stella F, dal cielo): sopra il nemico arriva una mano gigante con un vassoio stracarico, che lo
-- insegue traballando ("ATTENTO, ATTENTO..."). "OPS!": cade una tazzina (cerchio piccolo). "OPS OPS!": cade
-- un vaso (cerchio medio). Poi la mano inciampa: "NON L'HO FATTO APPOSTA!" e giu' il pianoforte nel cerchio
-- grande, "SBADABAM!". Alla fine la mano si copre gli occhi per la vergogna e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(255, 220, 185)
	local TRAY = Color3.fromRGB(200, 200, 210)
	local CUP = Color3.fromRGB(250, 250, 250)
	local VASE = Color3.fromRGB(70, 120, 210)
	local HIGH = 13

	local function clumsy(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		local t = S.enemy(u, 70)
		local function under()
			if t and t.alive then
				return S.ground(G.pos(t))
			end
			return S.front(u, 14, rec.ps.aim)
		end
		-- la mano: palmo, quattro dita, pollice, e il vassoio sopra
		local parts = {}
		local function add(size, off, col, shape, mat)
			parts[#parts + 1] = { p = S.part({ size = size, color = col, shape = shape, mat = mat, life = 4.6 }), off = off }
			return parts[#parts].p
		end
		add(Vector3.new(3, 0.8, 3.2), CFrame.new(0, 0, 0), SKIN)
		for i = 1, 4 do
			add(Vector3.new(0.6, 0.6, 2), CFrame.new(-1.1 + (i - 1) * 0.73, 0, -2.4), SKIN)
		end
		add(Vector3.new(0.6, 0.6, 1.6), CFrame.new(1.9, 0, -0.4) * CFrame.Angles(0, 0.7, 0), SKIN)
		add(Vector3.new(0.3, 5, 5), CFrame.new(0, 0.6, -0.6) * CFrame.Angles(0, 0, math.pi / 2), item.colors[2] or TRAY, "Cylinder", "Metal")
		local cup = add(Vector3.new(0.9, 0.9, 0.9), CFrame.new(-1.2, 1.2, -0.6), CUP, nil, "Glass")
		local vase = add(Vector3.new(1.3, 1.8, 1.3), CFrame.new(1.2, 1.7, -0.6), VASE, "Ball", "Glass")
		local piano = S.model(item, { height = 3.5 })
		S.remove(piano, 4.6)
		local pianoOn = true
		local hp = under() + UP * (HIGH + 12)
		local follow, wob = true, 0.15
		S.loop(function(dt, tt)
			if not S.alive(rec) or tt > 4.4 then
				return false
			end
			if follow then
				hp = hp:Lerp(under() + UP * HIGH, math.min(1, dt * 3))
			end
			local cf = CFrame.new(hp) * CFrame.Angles(math.sin(tt * 9) * wob, tt * 0.5, math.cos(tt * 7) * wob)
			for i = 1, #parts do
				local pc = parts[i]
				if pc.p.Parent and pc.off then
					pc.p.CFrame = cf * pc.off
				end
			end
			if pianoOn and piano.Parent then
				S.place(piano, cf * CFrame.new(0, 2.6, -0.6))
			end
			return true
		end, 4.6)
		S.say(parts[1].p, "ATTENTO, ATTENTO...", SKIN, 1)
		-- una cosa che cade dalla mano su un cerchio
		local function drop(obj, idx, r, dmg, text, word, warnT, opts)
			local at = under()
			S.warn(at, r, warnT, c)
			S.say(parts[1].p, text, c, 0.8)
			parts[idx].off = nil
			local from = obj.Position
			S.fly(obj, from, at + UP * 0.6, warnT, 1, function()
				S.remove(obj)
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.show("label", at + UP * 4, { tx = word, c = c, size = 1 })
				S.show("props", at + UP, { c = obj.Color, n = 6 })
				opts.bag = rec
				opts.fx = item.fx
				S.hit(u, at, r, dmg * k, opts)
			end, 1)
		end
		S.seq({
			{ 0.7, function()
				drop(cup, 8, 2.5, 4, "OPS!", "CLINK!", 0.6, { knock = 10 })
			end },
			{ 1.3, function()
				wob = 0.3
				drop(vase, 9, 3.5, 6, "OPS OPS!", "CRASH!", 0.6, { knock = 20, stun = 0.4 })
			end },
			{ 1.9, function()
				if not (u.alive and S.alive(rec) and piano.Parent) then
					return
				end
				follow = false
				wob = 0.5
				pianoOn = false
				local at = S.ground(hp - UP * HIGH)
				local R = math.clamp(5.5 * (item.size or 1), 5, 8)
				S.warn(at, R, 0.8, c)
				S.say(parts[1].p, "NON L'HO FATTO APPOSTA!", c, 1.2)
				local from = S.cf(piano).Position
				S.anim(0.8, function(a)
					if piano.Parent then
						S.place(piano, CFrame.new(from:Lerp(at + UP * 1.8, a * a)) * CFrame.Angles(a * 0.6, 0, a * 0.3))
					end
				end, function()
					if not (u.alive and S.alive(rec)) then
						return
					end
					S.show("label", at + UP * 6, { tx = "SBADABAM!", c = c, size = 1.4 })
					S.fx("quake", { pos = at, r = R + 2 })
					S.shake(at, 1.3)
					S.hit(u, at, R, 14 * k, { knock = 40, stun = 1, fx = item.fx, bag = rec })
					S.fade(piano, 0.8)
				end)
			end },
			{ 2.8, function()
				-- la mano si copre gli occhi e se ne va
				S.show("bubble", hp, { tx = "...SCUSA", c = SKIN, dur = 0.8 })
				local p0 = hp
				follow = false
				S.anim(0.8, function(a)
					hp = p0 + UP * (a * 14)
				end)
				for i = 1, #parts do
					S.fade(parts[i].p, 0.8)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			S.seq({ { 0.2, function()
				clumsy(rec)
			end } })
		end,
	}
end
