-- DESTRIERO DI FUOCO (stella M, mount): il cavallo di fiamme galoppa e lascia la scia di fuoco come sempre.
-- Ogni tanto ha SETE: accanto al nemico compare un abbeveratoio di legno e il cavallo ci corre a bere,
-- "GLU GLU...". Ma lui e' di fuoco: "SSSSSH!", l'acqua diventa una nuvola di vapore bollente che scotta e
-- rallenta chi c'e' attorno (cerchio d'avviso). Pieno di vapore fischia come una locomotiva, "TU-TUUU!",
-- e parte in carica lungo la corsia accesa sbuffando "CIUF! CIUF!", travolgendo chi trova.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 90, 50)
	local WATER = Color3.fromRGB(70, 160, 230)
	local STEAM = Color3.fromRGB(245, 245, 250)
	local FIRE = Color3.fromRGB(255, 120, 30)

	local function drink(me, t, rec)
		if me.abbevera or not (me.alive and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or FIRE)
		me.abbevera = true
		me.dash = nil
		S.hold(me, 3.1)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local TR = S.ground(P + side * 4)
		local life = 3.4
		local trough = S.part({ size = Vector3.new(1.8, 1.4, 4.2), cf = S.face(TR + UP * 0.7, d), color = WOOD, mat = "Wood", life = life })
		local water = S.part({ size = Vector3.new(1.4, 0.2, 3.8), cf = S.face(TR + UP * 1.35, d), color = WATER, transp = 0.2, life = life })
		S.fx("build", { c = WOOD, pos = TR, r = 2.5 })
		S.say(me.model, "SETE!", c, 0.6)
		local O = me.pos
		local stand = S.ground(TR - side * 2.6)
		S.anim(0.45, function(a)
			if me.alive then
				me.pos = S.ground(O:Lerp(stand, a))
				me.facing = side
			end
		end)
		local C = (P + TR) / 2
		S.seq({
			{ 0.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", TR + UP * 4, { tx = "GLU GLU...", c = WATER, size = 0.9 })
				S.warn(C, 5.5, 0.8, STEAM)
				local w0 = water.CFrame
				S.anim(0.7, function(a)
					if water.Parent then
						water.CFrame = w0 - UP * (0.9 * a)
					end
				end)
			end },
			{ 1.32, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", C + UP * 6, { tx = "SSSSSSH!", c = STEAM, size = 1.3 })
				S.show("smoke", C + UP, { c = STEAM, n = 8, r = 5 })
				S.show("smoke", me.model, { c = STEAM, n = 4 })
				S.fx("cloud", { c = STEAM, pos = C + UP * 2, r = 5, time = 1 })
				S.hit(me, C, 5.5, 5 * k, { knock = 8, slow = 1.5, fx = item.fx, bag = rec })
				S.fade(water, 0.3)
			end },
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(me.model, "TU-TUUU!", c, 0.7)
				S.show("smoke", me.model, { c = STEAM, n = 6 })
				local A = me.pos
				local dd = G.flatDir(A, P)
				if dd.Magnitude < 0.1 then
					dd = d
				end
				local B = A + dd * 20
				me.facing = dd
				local lane = S.part({ size = Vector3.new(3.5, 0.15, 20), cf = CFrame.lookAt((A + B) / 2 + UP * 0.1, B + UP * 0.1), color = c, neon = true, transp = 0.55, life = 1.3 })
				S.warn(P, 4, 0.7, c)
				G.after(0.7, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local seen = {}
					local prev = A
					S.anim(0.5, function(a)
						if not me.alive then
							return
						end
						local cur = S.ground(A:Lerp(B, a))
						me.pos = cur
						S.sweep(me, prev, cur, 3, 9 * k, { knock = 35, up = 10, burn = 1.5, fx = item.fx, bag = rec }, seen)
						prev = cur
					end)
					for i = 0, 1 do
						G.after(i * 0.25, function()
							if me.alive then
								S.show("label", me.pos + UP * 7, { tx = "CIUF!", c = STEAM, size = 0.9 })
								S.show("smoke", me.pos + UP * 4, { c = STEAM, n = 3 })
							end
						end, "destriero ciuf")
					end
					S.fade(lane, 0.3)
				end, "destriero carica")
			end },
			{ 2.9, function()
				S.fade(trough, 0.4)
				me.abbevera = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 35, pause = 3.0, next = G.now() + 0.4, fn = function(me, t)
				return drink(me, t, rec)
			end }
		end,
	}
end
