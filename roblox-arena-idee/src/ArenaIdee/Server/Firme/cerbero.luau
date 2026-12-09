-- CERBERO (stella C): "BAU! BAU! BAU!": le tre teste abbaiano una dopo l'altra e ogni latrato e'
-- un anello di fuoco che corre sul prato in una direzione diversa (sinistra, centro, destra; prima si
-- accende la sua striscia). Poi la caccia: sotto un massimo di tre nemici compaiono tre segni di
-- morso rossi, e cerbero li salta addosso uno dopo l'altro: ogni testa morde un nemico diverso
-- ("GNAM!"), lasciando una fiammella. Alla fine si siede e ansima soddisfatto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 110, 30)
	local BLOOD = Color3.fromRGB(200, 40, 40)

	local function rotY(v, ang)
		local c, s = math.cos(ang), math.sin(ang)
		return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
	end

	local function hunt(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		S.hold(me, 3.8)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local len = 18

		-- 1) tre latrati: anelli di fuoco che corrono (ognuno con la sua striscia)
		for i = 1, 3 do
			local d = rotY(dir, math.rad((i - 2) * 40))
			for j = 1, 3 do
				S.warn(S.ground(me.pos + d * (j * 5.5)), 2.2, 1.1 + (i - 1) * 0.3, c)
			end
			S.seq({
				{ 0.6 + (i - 1) * 0.3, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.say(model, "BAU!", c, 0.4)
					S.pose(model, "Head", CFrame.Angles(math.rad(-15), 0, 0), 0.08)
					local ring = S.part({ size = Vector3.new(0.3, 3, 3), shape = "Cylinder", color = c, neon = true, transp = 0.2, life = 1 })
					local from = me.pos + UP * 1
					local prev = from
					local seen = {}
					S.anim(0.5, function(a)
						if not (ring.Parent and me.alive) then
							return
						end
						local p = from + d * len * a
						local s = 3 + a * 2
						ring.Size = Vector3.new(0.3, s, s)
						ring.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
						S.sweep(me, prev, p, 1.5, 4 * k, { knock = 15, burn = 1.5, fx = item.fx, bag = rec }, seen)
						prev = p
					end, function()
						S.fade(ring, 0.2)
					end)
				end },
			})
		end

		-- 2) tre morsi su tre nemici diversi
		S.seq({
			{ 1.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local foes = G.targets(me.team, me.pos, 22)
				local marks = {}
				for i = 1, math.min(3, #foes) do
					marks[i] = { u = foes[i].u, at = S.ground(G.pos(foes[i].u)) }
					S.warn(marks[i].at, 2.5, 0.6 + (i - 1) * 0.35, BLOOD)
				end
				for i = 1, #marks do
					G.after(0.6 + (i - 1) * 0.35, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						local m = marks[i]
						local from = me.pos
						local to = m.at - G.flatDir(from, m.at) * 1.5
						me.facing = G.flatDir(from, m.at)
						S.anim(0.15, function(a)
							if me.alive then
								me.pos = S.ground(from:Lerp(to, a))
								me.hover = math.sin(a * math.pi) * 2
							end
						end, function()
							me.hover = 0
							if not me.alive then
								return
							end
							S.fx("bite", { model = model, pos = m.at })
							S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.05)
							G.after(0.15, function()
								if model.Parent then
									S.pose(model, "Jaw", CFrame.new(), 0.1)
								end
							end, "morso")
							local n = S.hit(me, m.at, 2.5, 6 * k, { knock = 25, fx = item.fx, bag = rec })
							if n > 0 then
								S.show("label", m.at + UP * 4, { tx = "GNAM!", c = BLOOD })
							end
							S.fx("poof", { pos = m.at, r = 1.2, c = c })
						end)
					end, "morso")
				end
			end },
			-- 3) si siede e ansima
			{ 3.4, function()
				if me.alive and model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.3)
					S.say(model, "HAH HAH HAH", Color3.new(1, 1, 1), 0.9)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 20,
				pause = 3.5,
				fn = function(me, t)
					return hunt(me, t, rec)
				end,
			}
		end,
	}
end
