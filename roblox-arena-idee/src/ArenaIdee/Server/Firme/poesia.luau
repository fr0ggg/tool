-- POESIA (stella K, shoot): i versi d'amore che inseguono i nemici restano. Al primo colpo e poi ogni
-- quattro, proprio sul nemico si srotola dall'alto una grande pergamena (il cerchio e' l'avviso): ci si
-- scrivono da sole tre righe e da ognuna vola via una parolina gentile che lo coccola di cuoricini.
-- Poi la pergamena si riavvolge di scatto verso l'alto e se lo porta dietro in aria: "VERSO LIBERO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 235, 220)
	local ROSE = Color3.fromRGB(240, 110, 160)
	local INK = Color3.fromRGB(150, 40, 90)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local WORDS = { "CIAO, SOLE!", "SEI UN FIORE!", "CHE STELLA!" }
	local TOP = 10

	local function declaim(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PAPER
		local cR = item.colors[2] or ROSE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- la pergamena sta in piedi sul nemico, girata verso di te (+Z locale guarda chi spara)
		local B = P + d * 0.8
		local face = CFrame.lookAt(B, B + d)
		local L = 2.8
		local rodT = S.part({ shape = "Cylinder", size = Vector3.new(7.2, 0.7, 0.7), color = WOOD, mat = "Wood", life = L })
		local rodB = S.part({ shape = "Cylinder", size = Vector3.new(7.2, 0.7, 0.7), color = WOOD, mat = "Wood", life = L })
		local sheet = S.part({ size = Vector3.new(6.4, 0.1, 0.15), color = cP, mat = "Fabric", life = L })
		local lines = {}
		for i = 1, 3 do
			lines[i] = S.part({ size = Vector3.new(4.6, 0.3, 0.05), color = INK, transp = 1, life = L })
		end
		local st = { bot = TOP - 0.2, shown = 0 }
		S.loop(function()
			if not sheet.Parent then
				return false
			end
			local h = math.max(0.1, TOP - st.bot)
			rodT.CFrame = face * CFrame.new(0, TOP, 0)
			rodB.CFrame = face * CFrame.new(0, st.bot, 0)
			sheet.Size = Vector3.new(6.4, h, 0.15)
			sheet.CFrame = face * CFrame.new(0, st.bot + h / 2, 0)
			for i = 1, 3 do
				local y = TOP - 1.6 - (i - 1) * 1.8
				lines[i].CFrame = face * CFrame.new(0, y, 0.12)
				lines[i].Transparency = (i <= st.shown and y > st.bot + 0.4) and 0 or 1
			end
			return true
		end, L)
		S.warn(P, 3.5, 1.5, c)
		S.say(rodT, "UNA POESIA PER TE!", cR, 0.8)
		S.anim(0.45, function(a)
			st.bot = TOP - 0.2 - (TOP - 1.4) * S.ease.out(a)
		end)
		for i = 1, 3 do
			G.after(0.55 + (i - 1) * 0.3, function()
				if not (u.alive and sheet.Parent) then
					return
				end
				st.shown = i
				local wp = (face * CFrame.new(0, TOP - 1.6 - (i - 1) * 1.8, 0.4)).Position
				S.show("label", wp, { tx = WORDS[i], c = cR, size = 0.8 })
				S.show("glyphs", P + UP * 3, { tx = "♥", c = cR, n = 3, mode = "rise" })
				local _, list = S.hit(u, P, 3.5, 2 * k, { knock = 0, fx = item.fx, bag = w })
				if i == 3 then
					for j = 1, #(list or {}) do
						S.status(list[j].u, "charm", 0.8, 1, u)
					end
				end
			end, "poesia verso")
		end
		G.after(0.95, function()
			S.warn(P, 3.5, 0.6, c)
		end, "poesia avviso")
		G.after(1.55, function()
			if not (u.alive and sheet.Parent) then
				return
			end
			-- si riavvolge di colpo verso l'alto
			local b0 = st.bot
			S.anim(0.2, function(a)
				st.bot = b0 + (TOP - 0.2 - b0) * a
			end)
			S.show("label", P + UP * 7, { tx = "VERSO LIBERO!", c = cR, size = 1.2 })
			S.show("sparkle", P + UP * 3, { c = cR, n = 8 })
			S.hit(u, P, 3.5, 6 * k, { knock = 8, up = 28, fx = item.fx, bag = w })
		end, "poesia libero")
		G.after(2.05, function()
			S.say(rodT, "GRAZIE, GRAZIE!", cR, 0.6)
			S.fade(rodT, 0.6)
			S.fade(rodB, 0.6)
			S.fade(sheet, 0.6)
			for i = 1, 3 do
				S.fade(lines[i], 0.4)
			end
		end, "poesia inchino")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			declaim(ps, item, w)
		end,
	}
end
