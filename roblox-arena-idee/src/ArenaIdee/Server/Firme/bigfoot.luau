-- BIGFOOT (stella D): il grosso peloso carica come sempre, ma ogni tanto sparisce in uno sbuffo e
-- riappare di lato, color seppia e sfarfallante come in una vecchia foto: attraversa di corsa la
-- strada del nemico lasciando sei impronte giganti. Poi si gira e saluta con la mano ("NIENTE FOTO, GRAZIE!"),
-- le impronte si accendono (cerchi), "CLICK!" scatta il flash e chi ci sta sopra inciampa.
-- Spuntano due abeti, uno sbuffo, e lui e' gia' tornato al suo posto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEPIA = Color3.fromRGB(190, 150, 100)
	local PRINT = Color3.fromRGB(70, 50, 35)
	local GLOW = Color3.fromRGB(255, 190, 90)

	local function crossing(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		S.hold(me, 3.6)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, tp)
		local side = Vector3.new(-d.Z, 0, d.X)
		local a0 = S.ground(tp - side * 13)
		local a1 = S.ground(tp + side * 13)
		S.fx("poof", { pos = me.pos, r = 4, c = SEPIA })
		me.pos = a0
		me.facing = side
		S.show("tint", model, { c = SEPIA, dur = 3 })
		S.show("glitch", model, { c = SEPIA, dur = 1.4 })
		S.say(model, "HUUU!", SEPIA, 0.8)
		local prints, made = {}, 0
		S.anim(1.4, function(a)
			if not me.alive then
				return
			end
			me.pos = S.ground(a0:Lerp(a1, a))
			me.facing = side
			local want = math.floor(a * 6.99)
			while made <= want and made < 6 do
				made = made + 1
				local off = (made - 3.5) * 4
				local lr = (made % 2 == 0) and 1 or -1
				local at = S.ground(tp + side * off + d * lr * 0.9)
				prints[made] = { pos = at, part = S.part({ size = Vector3.new(2.2, 0.12, 3.6), cf = S.face(at + UP * 0.06, side), color = PRINT, transp = 0.1, life = 4 }) }
				S.shake(at, 1)
			end
		end)
		S.seq({
			{ 1.5, function()
				if not (me.alive and model.Parent) then
					return
				end
				me.facing = G.flatDir(me.pos, G.pos(t))
				S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(150)), 0.2)
				S.say(model, "NIENTE FOTO, GRAZIE!", Color3.new(1, 1, 1), 1)
				for i = 1, #prints do
					local p = prints[i]
					p.part.Color = GLOW
					p.part.Material = Enum.Material.Neon
					S.warn(p.pos, 2.4, 0.8, GLOW)
				end
			end },
			{ 1.8, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(110)), 0.15)
				end
			end },
			{ 2.0, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(150)), 0.15)
				end
			end },
			{ 2.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("flash", me.pos, { c = Color3.new(1, 1, 1), r = 30 })
				S.show("label", me.pos + UP * 6, { tx = "CLICK!", c = Color3.new(1, 1, 1) })
				local tripped = {}
				for i = 1, #prints do
					local p = prints[i]
					local list = S.targets(me.team, p.pos, 2.4)
					for j = 1, #list do
						local o = list[j].u
						if not tripped[o] then
							tripped[o] = true
							S.hitOne(me, o, 9 * k, { knock = 0, stun = 0.8, fx = rec.item.fx, bag = rec })
							G.knock(o, UP * 28 + side * 15)
							S.say(G.pos(o) + UP * 3.5, "INCIAMPO!", GLOW, 0.8)
						end
					end
					S.fade(p.part, 0.6)
				end
			end },
			{ 2.6, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.pose(model, "ArmR", CFrame.new(), 0.2)
				local trees = {}
				for i = 1, 2 do
					local tr = S.prop("tree", "pine", { Color3.fromRGB(40, 110, 50), Color3.fromRGB(100, 70, 40) }, 9)
					S.place(tr, CFrame.new(S.ground(me.pos + side * (i == 1 and 3 or -3) + d * 1.5)))
					S.grow(tr, 0.2, 1, 0.35)
					trees[i] = tr
				end
				S.seq({
					{ 0.4, function()
						if me.alive then
							S.fx("poof", { pos = me.pos, r = 4, c = Color3.fromRGB(60, 120, 60) })
							me.pos = home
						end
					end },
					{ 0.9, function()
						for i = 1, 2 do
							if trees[i].Parent then
								S.fade(trees[i], 0.5)
							end
						end
					end },
				})
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 3.6,
				fn = function(me, t)
					return crossing(me, t, rec)
				end,
			}
		end,
	}
end
