-- GATTO (stella A): si stiracchia, sbadiglia e ti ignora. Poi scatta: graffi a zig-zag fra i
-- nemici con tre segni di unghie per terra, soffia "FFSST!" col pelo ritto, e dall'alto cade un
-- vaso gigante su chi e' rimasto in piedi. Schiva sempre il primo colpo che prende.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAW = Color3.fromRGB(255, 120, 200)
	local VASE = Color3.fromRGB(80, 140, 220)

	-- tre graffi paralleli sul terreno lungo il tratto a-b
	local function scratch(a, b, c)
		local d = b - a
		local len = d.Magnitude
		if len < 0.5 then
			return
		end
		local f = Vector3.new(d.X, 0, d.Z).Unit
		local side = Vector3.new(-f.Z, 0, f.X)
		for i = -1, 1 do
			local m = S.ground((a + b) / 2 + side * (i * 0.7)) + UP * 0.08
			local p = S.part({ size = Vector3.new(0.18, 0.08, len), cf = CFrame.lookAt(m, m + f), color = c, neon = true, transp = 0.1, life = 2.5 })
			S.fade(p, 2.4)
		end
	end

	local function attack(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive) or me.busy then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, CLAW)
		local speed0 = me.speed
		me.busy = true
		me.dash = nil
		me.speed = 0
		local function restore()
			me.busy = nil
			me.speed = speed0
			me.hover = 0
			if model.Parent then
				S.pose(model, "Head", CFrame.new(), 0.2)
				S.pose(model, "Tail", CFrame.new(), 0.2)
			end
		end
		-- 1) si acquatta e mira: il percorso a zig-zag si vede per terra (0,6 s)
		local tp = G.pos(t)
		local f = G.flatDir(me.pos, tp)
		local side = Vector3.new(-f.Z, 0, f.X)
		local pts = {
			me.pos,
			S.ground(tp + side * 4.5 - f * 2),
			S.ground(tp - side * 4.5 + f * 1),
			S.ground(tp + side * 3.5 + f * 5),
		}
		for i = 1, 3 do
			S.fx("line", { from = pts[i] + UP * 0.2, to = pts[i + 1] + UP * 0.2, c = c, w = 1.2 })
		end
		S.warn(S.ground(tp), 4.5, 0.6, c)
		S.pose(model, "Head", CFrame.Angles(math.rad(15), 0, 0), 0.2)
		S.anim(0.6, function(a)
			if me.alive then
				me.hover = -0.3 * math.sin(a * math.pi * 0.5) + math.sin(a * 40) * 0.05 -- sedere che ondeggia
			end
		end)
		S.seq({
			-- 2) zig-zag: tre scatti, ognuno graffia chi attraversa
			{ 0.6, function()
				if not me.alive then
					restore()
					return
				end
				S.say(model, "MIAAAO!", c, 0.7)
				for i = 1, 3 do
					S.seq({
						{ (i - 1) * 0.16, function()
							if not me.alive then
								return
							end
							local a0, a1 = pts[i], pts[i + 1]
							S.anim(0.14, function(a)
								if me.alive then
									me.pos = S.ground(a0:Lerp(a1, a))
									me.facing = G.flatDir(a0, a1)
									me.hover = 0
								end
							end)
							scratch(a0, a1, c)
							S.fx("dash", { model = model, c = c })
							S.line(me, a0 + UP, a1 + UP, 2, 4 * k, { knock = 12, fx = item.fx, bag = rec })
						end },
					})
				end
			end },
			-- 3) soffia col pelo ritto: spinge via chi ha davanti
			{ 1.2, function()
				if not me.alive then
					restore()
					return
				end
				local back = G.flatDir(me.pos, G.pos(t))
				me.facing = back
				S.pose(model, "Tail", CFrame.Angles(math.rad(-60), 0, 0), 0.12)
				S.pose(model, "Head", CFrame.Angles(math.rad(-15), 0, 0), 0.12)
				S.anim(0.4, function(a)
					if me.alive then
						me.hover = math.sin(a * math.pi) * 0.6
					end
				end)
				S.say(model, "FFSST!", c, 0.9)
				S.fx("cone", { from = me.pos + UP, dir = back, range = 9, c = c })
				for _, e in ipairs(G.targets(me.team, me.pos, 9)) do
					G.knock(e.u, G.flatDir(me.pos, G.pos(e.u)) * 30 + UP * 10)
				end
			end },
			-- 4) un vaso gigante cade su chi e' rimasto in piedi (ombra 0,8 s)
			{ 1.7, function()
				if not me.alive then
					restore()
					return
				end
				local e = G.targets(me.team, me.pos, 30)[1]
				local at = S.ground(e and G.pos(e.u) or (me.pos + (me.facing or f) * 6))
				local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.6)
				S.warn(at, R, 0.8, VASE)
				local vase = S.prop("container", "vase", { item.colors[2] or VASE, VASE, Color3.fromRGB(240, 230, 200) }, 5 * math.clamp(item.size or 1, 0.8, 1.6))
				S.place(vase, CFrame.new(at + UP * 30))
				S.say(at + UP * 4, "OOPS!", Color3.new(1, 1, 1), 0.8)
				S.anim(0.8, function(a)
					if vase.Parent then
						S.place(vase, CFrame.new(at + UP * (30 * (1 - a * a))) * CFrame.Angles(0, a * 3, a * 0.4))
					end
				end, function()
					S.fx("boom", { pos = at + UP, r = R, c = VASE })
					S.fx("crater", { pos = at, r = R * 0.5 })
					S.shake(at, 1.5)
					S.say(at + UP * 3, "CRASH!", VASE, 0.9)
					S.hit(me, at, R, 10 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = rec })
					if vase.Parent then
						if G.Models and G.Models.shatter then
							G.Models.shatter(vase, at + UP, 35)
							S.remove(vase, 1.5)
						else
							S.fade(vase, 0.5)
						end
					end
				end)
				S.seq({
					{ 0.3, restore },
				})
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			local first = rec.units[1]
			if not (u and first and first.model) then
				return
			end
			local p = G.pos(first)
			local h = math.clamp(first.height or 3, 1.5, 10)
			local dir = G.flatDir(G.pos(u), p)
			if dir.Magnitude < 0.1 then
				dir = S.dir(u)
			end
			local side = Vector3.new(-dir.Z, 0, dir.X)
			-- si stiracchia, sbadiglia e ti ignora (gira la testa dall'altra parte)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					local speed0 = me.speed
					me.speed = 0
					me.facing = side
					S.pose(me.model, "LegFL", CFrame.Angles(math.rad(-50), 0, 0), 0.4)
					S.pose(me.model, "LegFR", CFrame.Angles(math.rad(-50), 0, 0), 0.4)
					S.pose(me.model, "Tail", CFrame.Angles(math.rad(-50), 0, 0), 0.4)
					me.hover = -0.25
					S.seq({
						{ 0.5, function()
							if me.alive and me.model then
								S.pose(me.model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.3)
								S.pose(me.model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.3)
								S.say(me.model, "UAAAH...", Color3.fromRGB(230, 230, 255), 0.8)
							end
						end },
						{ 1.0, function()
							if me.alive and me.model then
								S.pose(me.model, "Jaw", CFrame.new(), 0.2)
								S.pose(me.model, "LegFL", CFrame.new(), 0.3)
								S.pose(me.model, "LegFR", CFrame.new(), 0.3)
								S.pose(me.model, "Head", CFrame.Angles(0, math.rad(70), 0), 0.3)
								me.hover = 0
								S.say(me.model, "...MEH.", Color3.fromRGB(200, 200, 200), 0.8)
							end
						end },
						{ 1.7, function()
							if me.alive and me.model then
								S.pose(me.model, "Head", CFrame.new(), 0.15)
								S.pose(me.model, "Tail", CFrame.new(), 0.15)
								S.say(me.model, "!", Color3.fromRGB(255, 120, 200), 0.5)
								S.fx("pop", { pos = me.pos + UP * h, r = 1.5, c = CLAW })
								me.speed = math.max(speed0, 24)
							end
						end },
					})
				end
			end
			S.cine(u, {
				title = "TI IGNORA.",
				c = Color3.fromRGB(230, 230, 255),
				shots = {
					{ from = p + side * (h * 2.5) + UP * (h * 0.6), at = p + UP * (h * 0.5), t = 1.3, fov = 40 },
					{ from = p - dir * (h * 2) + UP * (h * 0.7), at = p + UP * (h * 0.6), t = 0.6, fov = 30 },
				},
			})
		end,
		onUnit = function(u, rec)
			u.dodge = 1 -- schiva il primo colpo (come la firma semplice)
			u.speed = math.max(u.speed or 24, 24)
			u.special = {
				every = 6,
				range = 22,
				pause = 2.6,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
