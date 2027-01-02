-- ROBOT MIMO (stella N, summon): il mimo meccanico che fa finta di essere te e si prende i colpi resta. Ogni
-- tanto pero' fa il gioco della PROSPETTIVA: in silenzio ("...") chiude un occhio-lampadina, allunga il
-- braccio e "prende" il nemico lontano tra pollice e indice. Sopra e sotto di lui compaiono due dita di luce
-- giganti (il cerchio avvisa) che si chiudono: "PIZZICATO!", resta schiacciato e fermo. Il mimo lo solleva
-- piano, prende la mira... e lo manda via con un colpetto di dito: "TIC!". Poi un inchino, muto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(25, 25, 30)
	local GLOW = Color3.fromRGB(200, 230, 255)

	local function pinch(me, target, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec) and target and target.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or INK
		local c = G.fxColor(item.fx, GLOW)
		S.hold(me, 2.6)
		local P = S.ground(G.pos(target))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.7
		local index = S.part({ size = Vector3.new(1.3, 1.3, 6), color = c, neon = true, transp = 0.5, life = L })
		local thumb = S.part({ size = Vector3.new(1.5, 1.5, 4.5), color = c, neon = true, transp = 0.5, life = L })
		local nail = S.part({ size = Vector3.new(1, 0.2, 1.1), color = cW, transp = 0.3, life = L })
		local st = { top = 9, bot = -1.5, lift = 0, flick = 0, show = 0 }
		S.loop(function()
			if not index.Parent then
				return false
			end
			local base = S.face(P + UP * st.lift, d)
			local icf = base * CFrame.new(0, st.top, 1.5) * CFrame.Angles(st.flick, 0, 0)
			index.CFrame = icf
			nail.CFrame = icf * CFrame.new(0, -0.7, -2.4)
			thumb.CFrame = base * CFrame.new(0, st.bot, 2) * CFrame.Angles(-0.15, 0, 0)
			index.Transparency = 1 - 0.5 * st.show
			thumb.Transparency = 1 - 0.5 * st.show
			return true
		end, L)
		S.say(model, "...", cW, 0.6)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.25)
		S.pose(model, "Head", CFrame.Angles(0, 0, math.rad(15)), 0.25)
		S.anim(0.35, function(a)
			st.show = a
		end)
		S.warn(P, 3.5, 0.8, c)
		S.seq({
			{ 0.55, function()
				S.anim(0.25, function(a)
					st.top = 9 - 3.6 * S.ease.out(a)
					st.bot = -1.5 + 2.2 * S.ease.out(a)
				end)
			end },
			{ 0.8, function()
				if not (S.alive(rec) and model.Parent) then
					return
				end
				S.show("label", P + UP * 8, { tx = "PIZZICATO!", c = cW })
				S.hit(me, P, 3.5, 4 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = rec })
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-110), 0, 0), 0.4)
				S.anim(0.5, function(a)
					st.lift = 1.5 * S.ease.out(a)
				end)
			end },
			{ 1.35, function()
				if not model.Parent then
					return
				end
				S.say(model, "(!)", cB, 0.5)
				S.warn(P, 4, 0.7, cW)
				S.anim(0.6, function(a)
					st.flick = -0.6 * a
					st.top = 5.4 + 1.5 * a
				end)
			end },
			{ 2.05, function()
				if not (S.alive(rec) and model.Parent) then
					return
				end
				S.anim(0.12, function(a)
					st.flick = -0.6 + 1.8 * a
				end)
				S.show("label", P + UP * 7, { tx = "TIC!", c = cW, size = 1.3 })
				S.show("ring", P + UP * 2, { c = c, r = 4 })
				S.hit(me, P, 4, 9 * k, { knock = 55, up = 16, fx = item.fx, bag = rec })
				S.pose(model, "ArmR", CFrame.new(), 0.3)
				S.pose(model, "Head", CFrame.Angles(math.rad(35), 0, 0), 0.3)
			end },
			{ 2.4, function()
				S.anim(0.25, function(a)
					st.show = 1 - a
				end)
				S.remove(index, 0.3)
				S.remove(thumb, 0.3)
				S.fade(nail, 0.25)
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.6,
				fn = function(me, target)
					return pinch(me, target, rec)
				end,
			}
		end,
	}
end
