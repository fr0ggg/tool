-- STRADINO (stella K, summon): l'operaio col gilet arancione si piazza davanti a te e incassa, come sempre.
-- Ogni tanto pero' trova una BUCA proprio sotto il nemico (il cerchio nero e' l'avviso): "QUI C'E' UNA
-- BUCA!". Con la pala ci butta dentro tre palate di ghiaia, "GHIAIA!", che lo rallenta, poi alza il pestello
-- di ferro e ripara la strada a colpi decisi: "E ORA SI PIGIA!"... "PUM!". Alla fine: "STRADA RIPARATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRAVEL = Color3.fromRGB(140, 135, 125)
	local TAR = Color3.fromRGB(45, 45, 48)
	local IRON = Color3.fromRGB(80, 80, 85)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function repair(me, t, rec)
		if me.buca or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.buca = true
		S.hold(me, 2.6)
		local item = rec.item
		local k = S.mul(item)
		local cO = item.colors[1] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(t))
		local R = 4
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2 * R, 2 * R), cf = CFrame.new(P + UP * 0.06) * VERT, color = TAR, life = 2.8 })
		local pile = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), cf = CFrame.new(P + UP * 0.1) * VERT, color = GRAVEL, mat = "Slate", life = 2.8 })
		S.say(me.model, "QUI C'E' UNA BUCA!", c, 0.8)
		S.warn(P, R, 1.05, c)
		local from = G.pos(me) + UP * 2
		for i = 1, 3 do
			G.after(0.2 + (i - 1) * 0.25, function()
				if not (me.model and me.model.Parent) then
					return
				end
				S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-120), 0, 0), 0.1)
				S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-100), 0, 0), 0.1)
				G.after(0.12, function()
					if me.model and me.model.Parent then
						S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-20), 0, 0), 0.1)
						S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-10), 0, 0), 0.1)
					end
				end, "stradino pala")
				local lump = S.part({ size = Vector3.new(1.2, 1, 1.2), cf = CFrame.new(from), color = GRAVEL, mat = "Slate", life = 1 })
				S.fly(lump, from, P + UP * 0.5, 0.35, 5, function()
					S.fade(lump, 0.2)
					S.show("props", P + UP, { mode = "cube", c = GRAVEL, n = 5, size = 0.4 })
					local s = 1.5 + i * 1.6
					pile.Size = Vector3.new(s * 0.35, s, s)
				end, 2)
			end, "stradino palata")
		end
		local ram = S.part({ size = Vector3.new(0.4, 6, 0.4), color = Color3.fromRGB(120, 85, 50), mat = "Wood", life = 2.8 })
		local foot = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 3, 3), color = IRON, mat = "Metal", life = 2.8 })
		local st = { y = 16 }
		S.loop(function(dt, tt)
			if not ram.Parent then
				return false
			end
			ram.CFrame = CFrame.new(P + UP * (st.y + 3.4))
			foot.CFrame = CFrame.new(P + UP * st.y) * VERT
			return tt < 2.7
		end, 2.8)
		S.seq({
			{ 1.25, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "GHIAIA!", c = GRAVEL, size = 1 })
				S.hit(me, P, R, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
				S.say(me.model, "E ORA SI PIGIA!", c, 0.8)
				S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-170), 0, 0), 0.3)
				S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-170), 0, 0), 0.3)
				S.warn(P, R + 0.5, 0.75, c)
				S.anim(0.6, function(a)
					st.y = 16 - 8 * S.ease.out(a)
				end)
			end },
			{ 1.9, function()
				S.anim(0.1, function(a)
					st.y = 8 - 7.6 * a
				end)
				if me.model and me.model.Parent then
					S.pose(me.model, "ArmR", CFrame.new(), 0.1)
					S.pose(me.model, "ArmL", CFrame.new(), 0.1)
				end
			end },
			{ 2.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "PUM!", c = c, size = 1.4 })
				S.fx("thud", { pos = P, r = R + 0.5 })
				S.shake(P, 1)
				S.hit(me, P, R + 0.5, 8 * k, { knock = 12, up = 8, stun = 0.8, fx = item.fx, bag = rec })
				pile.Size = Vector3.new(0.15, 2 * R - 0.4, 2 * R - 0.4)
				pile.Color = TAR
			end },
			{ 2.3, function()
				S.say(me.model, "STRADA RIPARATA!", c, 0.6)
				S.fade(ram, 0.3)
				S.fade(foot, 0.3)
				S.fade(hole, 0.5)
				S.fade(pile, 0.5)
			end },
			{ 2.6, function()
				me.buca = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.stradN = (rec.stradN or 0) + 1
			u.special = {
				every = 7,
				range = 30,
				pause = 2.4,
				next = G.now() + 0.5 + (rec.stradN - 1) * 3,
				fn = function(me, t)
					return repair(me, t, rec)
				end,
			}
		end,
	}
end
